import 'dart:async';

import 'json-file.dart';

sealed class ConversationEvent {
  const ConversationEvent();
}

final class Said extends ConversationEvent {
  const Said(this.text);

  final String text;
}

final class ParagraphEnded extends ConversationEvent {
  const ParagraphEnded();
}

final class TurnEnded extends ConversationEvent {
  const TurnEnded({this.problem});

  final String? problem;
}

final class LimitReached extends ConversationEvent {
  const LimitReached(this.resetsAt);

  final DateTime? resetsAt;
}

final class ProgramLeft extends ConversationEvent {
  const ProgramLeft(this.problem);

  final String problem;
}

typedef ToolAccess = ({String address, Map<String, String> headers, List<Json> definitions});

final class ConversationSetup {
  const ConversationSetup({
    required this.program,
    required this.folder,
    required this.model,
    required this.instructions,
    this.toolAccess,
  });

  final String program;
  final String folder;
  final String model;
  final String instructions;
  final ToolAccess? toolAccess;
}

abstract interface class Conversation {
  Stream<ConversationEvent> get events;

  Future<LimitReached?> readLimit();

  void ask(String text);

  void interrupt();

  void useModel(String model);

  void close();
}

Future<String?> askOnce(Conversation conversation, String question, {required Duration patience}) {
  final words = StringBuffer();
  final answer = Completer<String?>();
  void end(String? text) {
    if (!answer.isCompleted) answer.complete(text);
  }

  conversation.events.listen(
    (event) => switch (event) {
      Said(:final text) => words.write(text),
      ParagraphEnded() => words.writeln(),
      TurnEnded(:final problem) => end(problem == null ? words.toString() : null),
      LimitReached() || ProgramLeft() => end(null),
    },
  );
  unawaited(
    conversation.readLimit().then(
      (limit) => limit == null ? conversation.ask(question) : end(null),
      onError: (Object _) => end(null),
    ),
  );
  return answer.future.timeout(patience, onTimeout: () => null).whenComplete(conversation.close);
}
