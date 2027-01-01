import 'dart:async';

import 'package:obelus_core/obelus_core.dart';

final class FakeConversation implements Conversation {
  final _events = StreamController<ConversationEvent>();
  final List<String> asked = [];
  final List<String> models = [];
  Future<LimitReached?> limit = Future.value();
  int interruptions = 0;
  bool isClosed = false;

  @override
  Stream<ConversationEvent> get events => _events.stream;

  @override
  Future<LimitReached?> readLimit() => limit;

  @override
  void ask(String text) => asked.add(text);

  @override
  void interrupt() => interruptions++;

  @override
  void useModel(String model) => models.add(model);

  @override
  void close() => isClosed = true;

  void say(String text) => _events
    ..add(Said(text))
    ..add(const ParagraphEnded());

  void endTurn({String? problem}) => _events.add(TurnEnded(problem: problem));

  void reachLimit(DateTime? resetsAt) => _events.add(LimitReached(resetsAt));

  void leave(String problem) => _events.add(ProgramLeft(problem));
}
