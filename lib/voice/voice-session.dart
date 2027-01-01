import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:obelus_core/obelus_core.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../companion/companion.dart';
import '../reading/reading-provider.dart';
import '../reading/reading.dart';
import '../walk/performer.dart';
import '../walk/walk.dart';
import 'grammar.dart';
import 'hearing-state.dart';
import 'hearing.dart';
import 'hint.dart';
import 'sound-output.dart';
import 'spoken-command.dart';

final _hintsProvider = Provider<List<String>>((ref) {
  final pointed = ref.watch(placeProvider.select((place) => place.selection));
  final line = pointed ?? ref.watch(companionLightProvider);
  return hintsOf(splitLines(ref.watch(shownContentProvider)?.text ?? ''), line?.startLine ?? 1);
});

final _hearingPlaceProvider = Provider<HearingPlace?>(
  (ref) => ref.watch(hearingPlaceProvider(ref.watch(grammarProvider).locale)),
);

typedef Patience = ({Duration screen, Duration microphone});

final patienceProvider = Provider<Patience>(
  (ref) => (screen: const Duration(minutes: 5), microphone: const Duration(minutes: 20)),
);

final keepScreenOnProvider = Provider<void Function({required bool isOn})>(
  (ref) =>
      ({required isOn}) => WakelockPlus.toggle(enable: isOn).ignore(),
);

final class VoiceSession {
  VoiceSession(this._ref) {
    final phrases = _hearing.phrases.listen(_handle);
    _ref
      ..listen(_hintsProvider, (_, words) => _hearing.expect(words), fireImmediately: true)
      ..listen(grammarProvider, (_, _) => _stop())
      ..listen(_hearingPlaceProvider, (_, place) {
        if (_isOn && place != null) unawaited(_startAgain());
      })
      ..listen(performerProvider.select((performance) => performance.remarks.length), (_, _) {
        _noteWord();
      })
      ..onDispose(() {
        unawaited(phrases.cancel());
        _screenTimer?.cancel();
        _microphoneTimer?.cancel();
      });
  }

  final Ref _ref;
  Timer? _screenTimer;
  Timer? _microphoneTimer;

  Hearing get _hearing => _ref.read(hearingProvider.notifier);

  Companion get _companion => _ref.read(companionProvider.notifier);

  Reading get _reading => _ref.read(readingProvider);

  Grammar get _grammar => _ref.read(grammarProvider);

  bool get _isOn => _ref.read(hearingProvider).isOn;

  Future<void> toggle() async {
    if (_isOn) return _stop();
    await _hearing.start(_grammar.locale);
    if (_isOn && _ref.read(companionProvider).lines.isEmpty) _companion.begin();
  }

  Future<void> _startAgain() {
    _hearing.stop();
    return _hearing.start(_grammar.locale);
  }

  void _stop() {
    _companion.interrupt();
    _hearing.stop();
  }

  void _noteWord() {
    final (:screen, :microphone) = _ref.read(patienceProvider);
    final keepScreenOn = _ref.read(keepScreenOnProvider)..call(isOn: true);
    _screenTimer?.cancel();
    _screenTimer = Timer(screen, () => keepScreenOn(isOn: false));
    _microphoneTimer?.cancel();
    _microphoneTimer = Timer(microphone, () {
      if (_isOn) _stop();
    });
  }

  void _handle(List<String> readings) {
    _noteWord();
    if (_ref.read(performerProvider.notifier).repeats(readings.first)) {
      return _ref.read(canTalkOverProvider.notifier).giveUp();
    }
    final performer = _ref.read(performerProvider.notifier);
    final Performance(:telling, :isRunning) = _ref.read(performerProvider);
    switch (commandIn(readings, _grammar)) {
      case VoiceCommand.stopListening:
        _stop();
      case VoiceCommand.scrollDown:
        _reading.scroll(ScrollStep.pageDown);
      case VoiceCommand.scrollUp:
        _reading.scroll(ScrollStep.pageUp);
      case VoiceCommand.sayAgain when telling.sentences.isNotEmpty:
        performer.tellSentenceBefore();
      case VoiceCommand.pause when isRunning:
        performer.pause();
      case VoiceCommand.resume when !isRunning && !telling.isOver:
        performer.resume();
      case VoiceCommand.sayAgain || VoiceCommand.pause || VoiceCommand.resume || null:
        _companion.say(readings.first, alsoHeard: readings);
    }
  }
}

final voiceSessionProvider = Provider<VoiceSession>(VoiceSession.new);
