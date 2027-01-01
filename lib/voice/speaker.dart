import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:obelus_core/obelus_core.dart';

import '../setting/setting-store.dart';
import 'natural-voice.dart';
import 'sound-player.dart';
import 'sound-shape.dart';
import 'speaking-voice.dart';
import 'speech-model-provider.dart';
import 'system-voice.dart';
import 'voice-maker.dart';

final speakingVoiceProvider = Provider<SpeakingVoice>((ref) {
  final isNatural = ref.watch(
    settingsProvider.select(
      (settings) =>
          settings.voice.speaker != null &&
          NaturalVoiceModel.languages.contains(settings.language.code),
    ),
  );
  final isReady = ref.watch(speechModelStateProvider.select((state) => state is ModelReady));
  final voice = isNatural && isReady
      ? NaturalVoice(
          speaker: () => ref.read(settingsProvider).voice.speaker!,
          openMaker: () => IsolateVoiceMaker.start(_filesOf(ref.read(speechModelProvider))),
          player: EngineSoundPlayer(),
        )
      : openSystemVoice();
  ref.onDispose(voice.close);
  return voice;
});

VoiceFiles _filesOf(SpeechModel model) => (
  durationPredictor: model.pathOf(NaturalVoiceModel.durationPredictor),
  textEncoder: model.pathOf(NaturalVoiceModel.textEncoder),
  vectorEstimator: model.pathOf(NaturalVoiceModel.vectorEstimator),
  vocoder: model.pathOf(NaturalVoiceModel.vocoder),
  settings: model.pathOf(NaturalVoiceModel.settings),
  letters: model.pathOf(NaturalVoiceModel.letters),
  speakers: model.pathOf(NaturalVoiceModel.speakers),
);

final class Speaker extends Notifier<bool> {
  Completer<void>? _stopping;

  SpeakingVoice get _voice => ref.read(speakingVoiceProvider);

  @override
  bool build() => false;

  Duration get position => _voice.position;

  Future<SoundShape?> prepare(String text, String locale) async {
    try {
      return await _voice.prepare(text, locale);
    } on Exception {
      return null;
    }
  }

  Future<bool> speak(String text, String locale) async {
    final stopping = _stopping = Completer<void>();
    state = true;
    try {
      await Future.any([_voice.say(text, locale), stopping.future]);
      return true;
    } on Exception catch (error) {
      debugPrint('$error');
      return false;
    } finally {
      if (_stopping == stopping && ref.mounted) {
        _stopping = null;
        state = false;
      }
    }
  }

  void hold() => _voice.hold();

  void goOn() => _voice.goOn();

  Future<void> cut() {
    _fallSilent();
    return _voice.cut();
  }

  Future<void> stop() {
    _fallSilent();
    return _voice.stop();
  }

  void _fallSilent() {
    final stopping = _stopping;
    if (stopping == null) return;
    _stopping = null;
    state = false;
    stopping.complete();
  }
}

final speakerProvider = NotifierProvider<Speaker, bool>(Speaker.new);
