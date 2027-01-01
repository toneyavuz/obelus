import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:obelus_core/obelus_core.dart';

import '../companion/sentence-reader.dart';
import '../companion/spoken-form.dart';
import '../project/project-provider.dart';
import '../reading/reading-provider.dart';
import '../reading/reading.dart';
import '../voice/echo.dart';
import '../voice/grammar.dart';
import '../voice/hearing-state.dart';
import '../voice/hearing.dart';
import '../voice/sound-output.dart';
import '../voice/sound-shape.dart';
import '../voice/speaker.dart';
import 'cue.dart';
import 'telling.dart';
import 'walk.dart';

const _shortestReading = 24;
const _readingTimeOfLetter = Duration(milliseconds: 65);
const _clearlySpeaking = Duration(milliseconds: 250);
const _justBegun = Duration(milliseconds: 1500);

final readingPaceProvider = Provider<double>((ref) => 1);

final _isTalkedOverProvider = Provider<bool>((ref) {
  final HearingState(:stage, :partial) = ref.watch(hearingProvider);
  return stage == HearingStage.overhearing && partial.isNotEmpty;
});

typedef Remark = ({String text, CodePlace? place});

typedef NextStep = ({Duration? wait});

@immutable
final class Performance {
  const Performance({
    this.remarks = const [],
    this.isRunning = false,
    this.isSilent = false,
    this.scene,
    this.next,
    this.telling = const Telling(),
  });

  final List<Remark> remarks;
  final bool isRunning;
  final bool isSilent;
  final Scene? scene;
  final NextStep? next;
  final Telling telling;

  String get text => remarks.map((remark) => remark.text).join(' ');

  String? get sentence => isRunning ? remarks.lastOrNull?.text : null;

  Performance copyWith({
    List<Remark>? remarks,
    bool? isRunning,
    bool? isSilent,
    Scene? scene,
    NextStep? next,
    Telling? telling,
  }) => Performance(
    remarks: remarks ?? this.remarks,
    isRunning: isRunning ?? this.isRunning,
    isSilent: isSilent ?? this.isSilent,
    scene: scene ?? this.scene,
    next: next,
    telling: telling ?? this.telling,
  );
}

typedef _Line = ({Cue cue, int start, int count});

final class Performer extends Notifier<Performance> {
  final List<_Line> _script = [];
  int _upNext = 0;
  bool _isHalted = false;
  bool _isReturning = false;
  Completer<void>? _cut;
  Completer<void>? _next;
  Timer? _pause;
  DateTime? _readUntil;
  bool _isLookingAgain = false;
  bool _isPlaying = false;
  String? _headingTo;
  Timer? _holding;
  Object? _introduction;

  double get _pace => ref.read(readingPaceProvider);

  String get _locale => ref.read(grammarProvider).locale;

  Scene get _scene => ref.read(roomProvider).scene;

  @override
  Performance build() {
    ref
      ..watch(currentProjectProvider)
      ..listen(_isTalkedOverProvider, (_, isTalkedOver) => _yield(isTalkedOver: isTalkedOver))
      ..onDispose(_drop);
    _emptyScript();
    return const Performance();
  }

  ({String sentence, bool isAgain})? get cutSentence {
    final Telling(:sentences, :at, :reached, :isOver) = state.telling;
    return isOver ? null : (sentence: sentences[at].text, isAgain: reached > at + 1);
  }

  bool repeats(String heard) {
    if (state.sentence == null) return false;
    return isEcho(heard, _aloud(state.text), _locale);
  }

  String? get scriptPath => _headingTo ?? ref.read(openPathProvider);

  void beginTurn() {
    clear();
    _emptyScript();
    unawaited(ref.read(canTalkOverProvider.notifier).look());
    state = Performance(scene: _scene);
  }

  void _emptyScript() {
    _script.clear();
    _upNext = 0;
    _isHalted = false;
  }

  void add(Cue cue) {
    if (cue is Arrive) _headingTo = cue.stop.path;
    final start = state.telling.sentences.length;
    final sentences = cue is Speak ? _sentencesOf(cue) : const <String>[];
    _script.add((cue: cue, start: start, count: sentences.length));
    if (cue is Speak) {
      state = state.copyWith(
        next: state.next,
        telling: state.telling.withSentences([
          ...state.telling.sentences,
          for (final text in sentences)
            Sentence(text: text, place: _placeOf(cue), shape: SoundShape.awaited(text)),
        ]),
      );
      _prepareFrom(start);
    }
    unawaited(_play());
  }

  void tellAgain(String text, {CodePlace? place}) {
    beginTurn();
    state = state.copyWith(telling: const Telling(isEarlier: true));
    add(Speak(text, path: place?.path, lines: place?.lines));
  }

  void pause() {
    if (!state.isRunning) return;
    _halt();
    unawaited(ref.read(speakerProvider.notifier).cut());
  }

  void resume() => tellFrom(state.telling.isOver ? 0 : state.telling.at);

  void pauseOrResume() => state.isRunning ? pause() : resume();

  void repeat() => tellFrom(0);

  void tellSentenceBefore() {
    final at = state.telling.at;
    final hasBegun = state.isRunning && ref.read(speakerProvider.notifier).position > _justBegun;
    tellFrom(max(0, hasBegun ? at : at - 1));
  }

  void tellSentenceAfter() => tellFrom(state.telling.at + 1);

  void tellFrom(int sentence) {
    final telling = state.telling;
    if (telling.sentences.isEmpty) return;
    _halt();
    unawaited(ref.read(speakerProvider.notifier).cut());
    final at = min(sentence, telling.sentences.length);
    final line = _script.indexWhere((line) => at < line.start + line.count);
    _upNext = line == -1 ? _script.lastIndexWhere((line) => line.count > 0) + 1 : line;
    _isReturning = line != -1;
    _isHalted = false;
    state = state.copyWith(
      remarks: [
        for (final Sentence(:text, :place) in telling.sentences.take(at))
          (text: text, place: place),
      ],
      isRunning: line != -1,
      telling: telling.movedTo(at),
    );
    _prepareFrom(at);
    unawaited(_play());
  }

  Future<void> visit(CodePlace place) async {
    clear();
    await _arrive(place);
  }

  Future<void> lookAgain(CodePlace place) {
    _isLookingAgain = true;
    if (state.next != null) _waitForPerson();
    return _arrive(place);
  }

  Future<Duration?> introduce(String words) async {
    clear();
    final introduction = _introduction = Object();
    final shape = await ref.read(speakerProvider.notifier).prepare(words, _locale);
    if (shape == null || !ref.mounted || _introduction != introduction) return null;
    _script.add((cue: Introduce(words), start: state.telling.sentences.length, count: 0));
    _upNext = _script.length - 1;
    _isHalted = false;
    unawaited(_play());
    return shape.length;
  }

  void goOn() {
    if (_next?.isCompleted == false) _next!.complete();
  }

  void clear() {
    _drop();
    unawaited(ref.read(speakerProvider.notifier).stop());
  }

  void _yield({required bool isTalkedOver}) {
    final speaker = ref.read(speakerProvider.notifier);
    _holding?.cancel();
    if (isTalkedOver) {
      _holding = Timer(_clearlySpeaking, speaker.hold);
    } else {
      speaker.goOn();
    }
  }

  void _drop() {
    _halt();
    _headingTo = null;
  }

  void _halt() {
    _isHalted = true;
    _isReturning = false;
    _holding?.cancel();
    _readUntil = null;
    _isLookingAgain = false;
    _introduction = null;
    if (_cut?.isCompleted == false) _cut!.complete();
  }

  Future<void> _play() async {
    if (_isPlaying || _isHalted) return;
    _isPlaying = true;
    while (!_isHalted && _upNext < _script.length) {
      final cut = _cut = Completer<void>();
      final line = _script[_upNext++];
      final cue = line.cue;
      if (_isReturning) await _returnTo(_upNext - 1);
      if (!ref.mounted) return;
      if (cut.isCompleted) continue;
      if (cue.movesOn) await _untilRead(cut);
      if (!ref.mounted) return;
      if (cut.isCompleted) continue;
      switch (cue) {
        case Arrive(:final stop, :final walk):
          await _arrive(stop.place, walk);
        case ShowMap(:final paths):
          ref.read(roomProvider.notifier).pointAt(paths);
          state = state.copyWith(scene: _scene);
        case Introduce(:final words):
          ref.read(hearingProvider.notifier).pause();
          await Future.any([ref.read(speakerProvider.notifier).speak(words, _locale), cut.future]);
        case Speak():
          await _speak(line, cue, cut);
      }
      if (!ref.mounted) return;
    }
    _isPlaying = false;
    state = state.copyWith(isRunning: false);
    ref.read(hearingProvider.notifier).resume();
  }

  Future<void> _arrive(CodePlace place, [Walk? walk]) async {
    if (walk != null) ref.read(walkProvider.notifier).begin(walk);
    ref.read(readingProvider).open(place.path);
    ref.read(roomProvider.notifier).enter(Room.code);
    try {
      await ref.read(openContentProvider.future);
    } on ObelusFailure {
      return;
    }
    if (!ref.mounted || ref.read(openPathProvider) != place.path) return;
    if (place.lines case final lines?) _shineOn(lines);
  }

  void _shineOn(LineRange lines) {
    final lineCount = ref.read(openEntryProvider)?.lineCount ?? 0;
    if (lines.startLine <= lineCount) ref.read(companionLightProvider.notifier).shineOn(lines);
  }

  Future<void> _returnTo(int line) async {
    _isReturning = false;
    for (final (:cue, start: _, count: _) in _script.take(line).toList().reversed) {
      switch (cue) {
        case Arrive(:final stop, :final walk):
          return _arrive(stop.place, walk);
        case ShowMap(:final paths):
          return ref.read(roomProvider.notifier).pointAt(paths);
        case Speak(:final path?, :final lines?):
          return _arrive((path: path, lines: lines));
        case Speak() || Introduce():
          continue;
      }
    }
  }

  static CodePlace? _placeOf(Speak cue) => switch (cue) {
    Speak(:final path?, :final lines?) => (path: path, lines: lines),
    _ => null,
  };

  Future<void> _speak(_Line line, Speak cue, Completer<void> cut) async {
    final Speak(:path, :lines) = cue;
    if (path != null && path != ref.read(openPathProvider)) {
      await _arrive((path: path, lines: null));
      if (cut.isCompleted) return;
    }
    if (lines != null) {
      ref.read(roomProvider.notifier).enter(Room.code);
      _shineOn(lines);
    }
    if (cue.values.isNotEmpty) ref.read(exampleValuesProvider.notifier).write(cue.values);
    final place = _placeOf(cue);
    var isHeard = false;
    for (var index = max(line.start, state.telling.at); index < line.start + line.count; index++) {
      final words = state.telling.sentences[index].text;
      await _untilPersonIsQuiet(cut);
      if (cut.isCompleted) return;
      state = state.copyWith(
        remarks: [...state.remarks, (text: words, place: place)],
        isRunning: true,
        scene: _scene,
        telling: state.telling.movedTo(index, reached: index + 1),
      );
      isHeard = await Future.any([_say(words), cut.future.then((_) => false)]);
      if (!ref.mounted || cut.isCompleted) return;
      state = state.copyWith(
        isRunning: true,
        isSilent: !isHeard,
        telling: state.telling.movedTo(index + 1),
      );
    }
    if (!isHeard && (lines ?? _readUntil) != null) _giveTimeToRead(cue.text);
    if (lines != null) unawaited(_rememberVisit());
  }

  void _giveTimeToRead(String words) {
    final time = _readingTimeOfLetter * max(words.length, _shortestReading) * _pace;
    final now = DateTime.now();
    final busyUntil = _readUntil;
    _readUntil = (busyUntil != null && busyUntil.isAfter(now) ? busyUntil : now).add(time);
  }

  Future<void> _untilRead(Completer<void> cut) async {
    final time = _readUntil?.difference(DateTime.now()) ?? Duration.zero;
    _readUntil = null;
    if (!_isLookingAgain && time <= Duration.zero) return;
    final next = _next = Completer<void>();
    if (_isLookingAgain) {
      _waitForPerson();
    } else {
      _pause = Timer(time, goOn);
      _announce((wait: time));
    }
    await Future.any([next.future, cut.future]);
    _pause?.cancel();
    _isLookingAgain = false;
  }

  void _waitForPerson() {
    _pause?.cancel();
    _announce((wait: null));
  }

  void _announce(NextStep next) => state = state.copyWith(isRunning: true, next: next);

  Future<bool> _say(String sentence) {
    final hearing = ref.read(hearingProvider.notifier);
    ref.read(canTalkOverProvider) ? hearing.overhear() : hearing.pause();
    return ref.read(speakerProvider.notifier).speak(_aloud(sentence), _locale);
  }

  void _prepareFrom(int start) {
    for (final (index, sentence) in state.telling.sentences.indexed.skip(start)) {
      if (sentence.shape.isAwaited) unawaited(_shape(index, sentence));
    }
  }

  Future<void> _shape(int index, Sentence sentence) async {
    final shape = await ref.read(speakerProvider.notifier).prepare(_aloud(sentence.text), _locale);
    if (shape == null || !ref.mounted) return;
    final sentences = state.telling.sentences;
    if (sentences.elementAtOrNull(index) != sentence) return;
    state = state.copyWith(
      next: state.next,
      telling: state.telling.withSentences([...sentences]..[index] = sentence.shaped(shape)),
    );
  }

  String _aloud(String sentence) => ref.read(grammarProvider).speakAmounts(spokenForm(sentence));

  List<String> _sentencesOf(Speak cue) {
    final reader = SentenceReader();
    return [
      for (final sentence in [...reader.add('${cue.text} '), ?reader.finish()])
        ...withoutSemicolons(sentence, _locale),
    ];
  }

  Future<void> _untilPersonIsQuiet(Completer<void> cut) async {
    if (ref.read(hearingProvider).partial.isEmpty) return;
    final quiet = Completer<void>();
    final listening = ref.listen(hearingProvider.select((hearing) => hearing.partial.isEmpty), (
      _,
      isQuiet,
    ) {
      if (isQuiet && !quiet.isCompleted) quiet.complete();
    });
    await Future.any([quiet.future, cut.future]);
    listening.close();
  }

  Future<void> _rememberVisit() async {
    final content = ref.read(shownContentProvider);
    final desk = ref.read(deskProvider).value;
    if (content == null || desk == null) return;
    await desk.visit(content.path, content.hash);
  }
}

final performerProvider = NotifierProvider<Performer, Performance>(Performer.new);
