import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:obelus_core/obelus_core.dart';

import '../language/language-provider.dart';
import '../language/language.dart';
import '../project/project-provider.dart';
import '../setting/setting-store.dart';
import '../walk/cue.dart';
import '../walk/performer.dart';
import '../walk/telling.dart';
import 'assistant-provider.dart';
import 'companion-state.dart';
import 'instruction.dart';
import 'review-tools.dart';
import 'sentence-reader.dart';

const _keptLines = 12;
const _unknownRenewal = Duration(hours: 1);

final class ToolAccessKeeper extends Notifier<ToolAccess?> {
  @override
  ToolAccess? build() => null;

  void keep(ToolAccess access) => state = access;
}

final toolAccessProvider = NotifierProvider<ToolAccessKeeper, ToolAccess?>(ToolAccessKeeper.new);

final class _Turn {
  final SentenceReader reader = SentenceReader();
  bool isDropped = false;
  bool hasWordsOfPerson = false;
}

final class Companion extends Notifier<CompanionState> {
  final List<String> _untold = [];
  Conversation? _conversation;
  Future<Conversation?>? _opening;
  _Turn? _current;
  Assistant? _assistant;
  Language? _language;
  DateTime? _usedUpUntil;
  String? _project;
  int _beginnings = 0;

  Performer get _performer => ref.read(performerProvider.notifier);

  @override
  CompanionState build() {
    _project = ref.watch(currentProjectProvider);
    ref
      ..listen(settingsProvider.select((settings) => settings.assistant), (_, chosen) {
        if (chosen != _assistant) startOver();
      })
      ..listen(settingsProvider.select((settings) => settings.models[_assistant]), (_, model) {
        _usedUpUntil = null;
        if (model != null) _conversation?.useModel(model);
      })
      ..listen(performerProvider, (before, now) {
        _writeDown(now.telling, from: before?.telling.reached ?? 0);
        if (!now.isRunning && (before?.isRunning ?? false)) _keepTalk();
      })
      ..onDispose(_close);
    return const CompanionState();
  }

  void _writeDown(Telling telling, {required int from}) {
    if (telling.isEarlier || telling.reached <= from) return;
    for (final Sentence(:text, :place) in telling.sentences.getRange(from, telling.reached)) {
      state = state.withRemark((text: text, place: place));
    }
  }

  void say(String text, {List<String> alsoHeard = const []}) {
    state = state.withLine(TalkLine(text: text, isReviewer: true));
    final others = alsoHeard.where((other) => other != text).take(3).join(' | ');
    _talk(
      [
        '<reviewer>$text</reviewer>',
        if (others.isNotEmpty) '<also_heard_as>$others</also_heard_as>',
      ].join('\n'),
    );
  }

  void begin() => _talk('<event>The program opened on this project.</event>');

  void visit(String path) => _follow(path, 'The person picked this file on the map.');

  void openFolder(String name) => _follow(name, 'The person opened this folder on the map.');

  void goOnAfterApproval(String path) => _follow(
    path,
    'The person approved this file. Take them to the next changed one, or say that none is left.',
  );

  void explainSimpler(String words) => _follow(
    words,
    'The person did not understand what they heard last. Explain exactly that more simply.',
  );

  void explainByExample(String words) =>
      _follow(words, 'The person wants to hear what you said last once more, told as an example.');

  void goToStop(String title) => _follow(title, 'The person went to this stop of the walk.');

  void explain(String name) =>
      _follow(name, 'The person clicked on "$name" in your words. Take them there and explain it.');

  void lookAt(String place) =>
      _follow(place, 'The person points at lines and wants to talk about them.');

  void _follow(String place, String event) {
    state = state.withLine(TalkLine(text: place, isReviewer: true));
    _talk('<event>$event</event>');
  }

  void sayAgain(TalkLine line) {
    interrupt();
    _performer.tellAgain(line.text, place: line.place);
  }

  void interrupt() {
    _untold.clear();
    _dropTurn();
  }

  void startOver() {
    interrupt();
    _beginnings++;
    _current = null;
    _usedUpUntil = null;
    _close();
    state = CompanionState(lines: state.lines);
  }

  void _dropTurn() {
    _performer.clear();
    final turn = _current;
    if (turn == null || turn.isDropped) return;
    turn.isDropped = true;
    _conversation?.interrupt();
  }

  void perform(Cue cue) {
    if (_current?.isDropped ?? true) return;
    _performer.add(cue);
  }

  bool get hasWordsOfPerson => _current?.hasWordsOfPerson ?? false;

  void _keepTalk() {
    final desk = ref.read(deskProvider).value;
    final lines = state.lines;
    if (desk?.project.id != _project || lines.isEmpty) return;
    unawaited(desk!.keepTalk(lines.sublist(max(0, lines.length - _keptLines))));
  }

  void _talk(String words) {
    final cut = _performer.cutSentence;
    final telling = ref.read(performerProvider).telling;
    _dropTurn();
    if (telling.isEarlier) {
      _untold.add(
        '<event>The person listened once more to what you said earlier: "${telling.text}"</event>',
      );
    }
    if (cut case (:final sentence, :final isAgain)) {
      _untold.add(
        isAgain
            ? '<event>The person went back to hear "$sentence" once more and stopped there.</event>'
            : '<event>The person cut you off while you said "$sentence" and heard nothing after '
                  'it.</event>',
      );
    }
    _untold
      ..remove(words)
      ..add(words);
    unawaited(_goOn());
  }

  Future<void> _goOn() async {
    if (_current != null || _untold.isEmpty) return;
    if (_usedUpUntil?.isAfter(DateTime.now()) ?? false) return _stopAtLimit();
    final turn = _current = _Turn();
    _performer.beginTurn();
    state = state.thinking(isThinking: true);
    final conversation = await (_opening ??= _open());
    if (!ref.mounted || turn != _current) return;
    if (conversation == null) return _fail(state.problem ?? CompanionProblem.stopped);
    if (turn.isDropped) return _finish(turn);
    ref.read(reviewToolsProvider).beginTurn();
    final reporter = ref.read(screenReporterProvider);
    final String screen;
    final LimitReached? limit;
    try {
      (screen, limit) = await (reporter.describeScreen(), conversation.readLimit()).wait;
    } on Object catch (error) {
      debugPrint('$error');
      if (ref.mounted && turn == _current) _fail(CompanionProblem.stopped);
      return;
    }
    if (!ref.mounted || turn != _current) return;
    if (turn.isDropped) {
      reporter.forget();
      return _finish(turn);
    }
    if (limit != null) return _reachLimit(limit);
    turn.hasWordsOfPerson = _untold.any((words) => words.startsWith('<reviewer>'));
    conversation.ask([screen, ?_describeNewLanguage(), ..._untold].join('\n'));
    _untold.clear();
  }

  String? _describeNewLanguage() {
    final language = ref.read(languageProvider);
    if (language == _language) return null;
    _language = language;
    return '<event>The person changed the language of the program. Speak ${language.englishName} from now on.</event>';
  }

  Future<Conversation?> _open() async {
    final beginning = _beginnings;
    bool isStale() => !ref.mounted || beginning != _beginnings;
    final tools = ref.read(toolAccessProvider);
    final folder = ref.read(deskProvider).value?.project.root;
    final language = ref.read(languageProvider);
    _language = language;
    try {
      final programs = await ref.read(programsProvider.future);
      if (isStale()) return null;
      final assistant = ref.read(assistantProvider);
      _assistant = assistant;
      final program = programs[assistant];
      if (program == null) {
        ref.invalidate(programsProvider);
        state = state.failed(CompanionProblem.notInstalled);
        return null;
      }
      final login = await ref.refresh(loginProvider(assistant).future);
      if (isStale()) return null;
      if (login is! PlanLogin) {
        state = state.failed(
          login is PaidLogin ? CompanionProblem.paidLogin : CompanionProblem.notSignedIn,
        );
        return null;
      }
      final model = await ref.read(chosenModelProvider(assistant).future);
      if (isStale() || model == null || tools == null || folder == null) return null;
      ref.read(screenReporterProvider).forget();
      final conversation = await ref.read(startConversationProvider)(
        assistant,
        ConversationSetup(
          program: program,
          folder: folder,
          model: model,
          instructions: companionInstructions(language, assistant),
          toolAccess: tools,
        ),
      );
      if (isStale()) {
        conversation.close();
        return null;
      }
      _conversation = conversation;
      conversation.events.listen((event) => _take(conversation, event));
      return conversation;
    } on Exception catch (error) {
      debugPrint('$error');
      return null;
    }
  }

  void _take(Conversation conversation, ConversationEvent event) {
    if (conversation != _conversation) return;
    final turn = _current;
    switch (event) {
      case Said(:final text):
        if (turn case final talk? when !talk.isDropped) {
          talk.reader.add(text).map(Speak.new).forEach(_performer.add);
        }
      case ParagraphEnded():
        if (turn case final talk? when !talk.isDropped) {
          if (talk.reader.finish() case final rest?) _performer.add(Speak(rest));
        }
      case TurnEnded(:final problem):
        if (turn == null) return;
        if (problem != null && !turn.isDropped) {
          return _fail(_problemIn(problem), message: problem);
        }
        _finish(turn);
      case final LimitReached limit:
        _reachLimit(limit);
      case ProgramLeft(:final problem):
        _conversation = null;
        _opening = null;
        if (turn != null) _fail(_problemIn(problem), message: problem);
    }
  }

  void _finish(_Turn turn) {
    _current = null;
    state = state.thinking(isThinking: _untold.isNotEmpty);
    unawaited(_goOn());
  }

  void _reachLimit(LimitReached limit) {
    _usedUpUntil = limit.resetsAt ?? DateTime.now().add(_unknownRenewal);
    _stopAtLimit();
  }

  void _stopAtLimit() => _fail(CompanionProblem.limitReached, until: _usedUpUntil);

  void _fail(CompanionProblem problem, {String? message, DateTime? until}) {
    _current = null;
    _untold.clear();
    _close();
    state = state.failed(problem, message: message, until: until);
  }

  void _close() {
    final conversation = _conversation;
    _conversation = null;
    _opening = null;
    conversation?.close();
  }

  static CompanionProblem _problemIn(String message) =>
      RegExp('log ?in|sign in|authenticat|api key', caseSensitive: false).hasMatch(message)
      ? CompanionProblem.notSignedIn
      : CompanionProblem.stopped;
}

final companionProvider = NotifierProvider<Companion, CompanionState>(Companion.new);
