import 'dart:convert';
import 'dart:io';

import 'package:obelus_core/obelus_core.dart';
import 'package:path/path.dart' as p;

String saying(Object message) => "echo '${jsonEncode(message)}'";

String answering(int id, Object result) => '$hearing\n${saying({'id': id, 'result': result})}';

const hearing = r'read -r line; printf "%s\n" "$line" >> "$(dirname "$0")/heard"';

final class ScriptedProgram {
  const ScriptedProgram(this.folder);

  final String folder;

  Future<String> write(List<String> script) async {
    final program = p.join(folder, 'program');
    await File(program).writeAsString(['#!/bin/sh', ...script].join('\n'));
    await Process.run('chmod', ['+x', program]);
    return program;
  }

  Future<Conversation> start(Assistant assistant, List<String> script) async =>
      assistant.program.start(
        ConversationSetup(
          program: await write(script),
          folder: folder,
          model: 'quick',
          instructions: 'Talk.',
          toolAccess: (
            address: 'http://127.0.0.1:1/tool',
            headers: const {'x-obelus': 'key'},
            definitions: const [
              {'name': 'show'},
            ],
          ),
        ),
      );

  Future<List<Json>> heard() async => [
    for (final line in await File(p.join(folder, 'heard')).readAsLines()) jsonDecode(line) as Json,
  ];
}

Future<List<String>> told(Conversation conversation) => conversation.events
    .map(
      (event) => switch (event) {
        Said(:final text) => 'said $text',
        ParagraphEnded() => 'paragraph',
        TurnEnded(:final problem) => 'turn ${problem ?? 'well'}',
        LimitReached(:final resetsAt) => 'limited until ${resetsAt?.toUtc().toIso8601String()}',
        ProgramLeft(:final problem) => 'left $problem',
      },
    )
    .toList();
