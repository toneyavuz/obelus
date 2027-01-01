import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:obelus_core/obelus_core.dart';

import '../app/program.dart';
import 'hearing-state.dart';
import 'listener-program.dart';
import 'microphone.dart';
import 'speech-model-provider.dart';

const _releaseAfter = Duration(minutes: 5);

final systemLanguagesProvider = FutureProvider<Set<String>>((ref) async {
  if (!Platform.isMacOS) return const {};
  try {
    final result = await Process.run(ref.read(programPathProvider)('obelus-dictation'), [
      'languages',
    ]);
    final answer = jsonDecode(result.stdout as String);
    return switch (answer) {
      {'languages': final List<Object?> languages} => languages.whereType<String>().toSet(),
      _ => const {},
    };
  } on Exception {
    return const {};
  }
});

final hearingPlaceProvider = Provider.family<HearingPlace?, String>((ref, locale) {
  if (ref.watch(speechModelStateProvider) is ModelReady) return HearingPlace.whisper;
  final languages = ref.watch(systemLanguagesProvider).value ?? const {};
  return languages.contains(locale) ? HearingPlace.system : null;
});

abstract class Hearing extends Notifier<HearingState> {
  Stream<List<String>> get phrases;

  Future<void> start(String locale);

  void stop();

  Future<void> release();

  void pause();

  void overhear();

  void resume();

  void expect(List<String> words);
}

final class ProgramHearing extends Hearing {
  late final Microphone _microphone = ref.read(microphoneProvider);
  final _phrases = StreamController<List<String>>.broadcast();
  StreamSubscription<Uint8List>? _sound;
  StreamSubscription<HearingProblem>? _loss;
  ListenerProgram? _program;
  (HearingPlace, String)? _programKind;
  bool _isProgramReady = false;
  List<String> _words = const [];
  Timer? _releasing;

  @override
  Stream<List<String>> get phrases => _phrases.stream;

  @override
  HearingState build() {
    ref.onDispose(() {
      unawaited(_release());
      unawaited(_loss?.cancel());
      unawaited(_sound?.cancel());
      unawaited(_phrases.close());
    });
    return const HearingState();
  }

  @override
  Future<void> start(String locale) async {
    if (state.isOn) return;
    _releasing?.cancel();
    state = const HearingState(stage: HearingStage.starting);
    try {
      final sound = await _microphone.open();
      if (!state.isOn) return await _microphone.close();
      _sound = sound.listen(_hear, onError: (Object _) => _fail(HearingProblem.interrupted));
      _loss = _microphone.losses.listen(_fail);
      await _openProgram(locale);
    } on MicrophoneFailure catch (failure) {
      _fail(failure.problem);
    } on Exception {
      _fail(HearingProblem.interrupted);
    }
  }

  @override
  void stop() {
    unawaited(_loss?.cancel());
    _loss = null;
    unawaited(_sound?.cancel().then((_) => _microphone.close()));
    _sound = null;
    if (state.isOn) state = const HearingState();
    _program?.forget();
    _releasing?.cancel();
    _releasing = Timer(_releaseAfter, _release);
  }

  @override
  Future<void> release() {
    stop();
    return _release();
  }

  @override
  void pause() {
    if (!state.isOn) return;
    _program?.forget();
    state = const HearingState(stage: HearingStage.paused);
  }

  @override
  void overhear() {
    if (state.hears) state = state.copyWith(stage: HearingStage.overhearing);
  }

  @override
  void resume() {
    if (state.stage case HearingStage.paused || HearingStage.overhearing) {
      state = state.copyWith(stage: _stageOfProgram());
    }
  }

  @override
  void expect(List<String> words) {
    _words = words;
    if (_isProgramReady) _program?.expect(words);
  }

  Future<void> _openProgram(String locale) async {
    final place = ref.read(hearingPlaceProvider(locale));
    if (place == null) return _fail(HearingProblem.modelFailed);
    if (_programKind != (place, locale)) {
      unawaited(_release());
      final program = await _startProgram(place, locale);
      _program = program;
      _programKind = (place, locale);
      program.events.listen((event) => _take(program, event));
    }
    if (state.stage == HearingStage.starting) state = HearingState(stage: _stageOfProgram());
  }

  Future<ListenerProgram> _startProgram(HearingPlace place, String locale) {
    if (place == HearingPlace.system) {
      return ListenerProgram.start(ref.read(programPathProvider)('obelus-dictation'), [locale]);
    }
    final model = ref.read(speechModelProvider);
    return ListenerProgram.start(ref.read(programPathProvider)('obelus-whisper'), [
      model.pathOf(whisperModel),
      model.pathOf(voiceDetectorModel),
      locale.split('-').first,
    ]);
  }

  HearingStage _stageOfProgram() => _isProgramReady ? HearingStage.listening : HearingStage.loading;

  void _hear(Uint8List sound) {
    if (state.hears) _program?.hear(sound);
  }

  void _take(ListenerProgram program, ListenerEvent event) {
    if (program != _program) return;
    switch (event) {
      case ListenerPreparing():
        if (state.stage == HearingStage.loading) {
          state = const HearingState(stage: HearingStage.preparing);
        }
      case ListenerReady():
        _isProgramReady = true;
        program.expect(_words);
        if (state.stage case HearingStage.loading || HearingStage.preparing) {
          state = const HearingState(stage: HearingStage.listening);
        }
      case PartlyHeard(:final text):
        if (state.hears) state = state.copyWith(partial: text);
      case PhraseHeard(:final readings):
        if (!state.hears) return;
        state = state.copyWith(partial: '');
        _phrases.add(readings);
      case ListenerEnded():
        final wasReady = _isProgramReady;
        unawaited(_release());
        if (state.isOn) _fail(wasReady ? HearingProblem.interrupted : HearingProblem.modelFailed);
    }
  }

  Future<void> _release() async {
    _releasing?.cancel();
    final program = _program;
    _program = null;
    _programKind = null;
    _isProgramReady = false;
    await program?.close();
  }

  void _fail(HearingProblem problem) {
    stop();
    state = HearingState(problem: problem);
  }
}

final hearingProvider = NotifierProvider<Hearing, HearingState>(ProgramHearing.new);
