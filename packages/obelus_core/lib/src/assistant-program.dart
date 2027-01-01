import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

import 'conversation.dart';
import 'login.dart';

typedef AssistantModel = ({String id, String name});

// Each of these programs takes a key from its surroundings before the plan of the person, and a key
// is paid for by use. So every program names what it must not inherit.
abstract interface class AssistantProgram {
  String get command;

  String? get placeInNpm;

  RegExp get paidOrInherited;

  List<String> get signIn;

  Future<Login> readLogin(String program);

  Future<List<AssistantModel>> readModels(String program);

  Future<Conversation> start(ConversationSetup setup);
}

Map<String, String> environmentFor(
  AssistantProgram assistant,
  String program,
  Map<String, String> own,
) => {
  for (final MapEntry(key: name, :value) in own.entries)
    if (!assistant.paidOrInherited.hasMatch(name)) name: value,
  'PATH': [p.dirname(program), own['PATH'] ?? ''].join(Platform.isWindows ? ';' : ':'),
};

Future<String?> findProgram(AssistantProgram assistant) async {
  final environment = Platform.environment;
  for (final place in placesOf(assistant, environment, isWindows: Platform.isWindows)) {
    if (await File(place).exists()) return place;
  }
  return Platform.isWindows ? null : _askShell(environment['SHELL'], assistant.command);
}

List<String> placesOf(
  AssistantProgram assistant,
  Map<String, String> environment, {
  required bool isWindows,
}) {
  final style = isWindows ? p.windows : p.posix;
  final command = assistant.command;
  final home = environment[isWindows ? 'USERPROFILE' : 'HOME'] ?? '';
  final path = environment[isWindows ? 'Path' : 'PATH'] ?? environment['PATH'] ?? '';
  final named = path.split(isWindows ? ';' : ':').where((folder) => folder.isNotEmpty);
  if (!isWindows) {
    return [
      for (final folder in [
        ...named,
        style.join(home, '.local', 'bin'),
        style.join(home, '.$command', 'local'),
        '/opt/homebrew/bin',
        '/usr/local/bin',
      ])
        style.join(folder, command),
    ];
  }
  return [
    for (final folder in [
      ...named,
      style.join(home, '.local', 'bin'),
      if (environment['APPDATA'] case final roaming?) style.join(roaming, 'npm'),
    ]) ...[
      style.join(folder, '$command.exe'),
      if (assistant.placeInNpm case final place?) style.joinAll([folder, ...place.split('/')]),
    ],
  ];
}

Future<String?> _askShell(String? shell, String command) async {
  if (shell == null) return null;
  try {
    final result = await Process.run(shell, ['-lic', 'command -v $command']);
    final path = (result.stdout as String).trim().split('\n').last;
    return path.startsWith('/') && await File(path).exists() ? path : null;
  } on ProcessException {
    return null;
  }
}

Future<Process> startProgram(
  AssistantProgram assistant,
  String program,
  List<String> arguments, {
  String? folder,
}) => Process.start(
  program,
  arguments,
  workingDirectory: folder,
  environment: environmentFor(assistant, program, Platform.environment),
  includeParentEnvironment: false,
);

Future<ProcessResult> runProgram(
  AssistantProgram assistant,
  String program,
  List<String> arguments,
) => Process.run(
  program,
  arguments,
  environment: environmentFor(assistant, program, Platform.environment),
  includeParentEnvironment: false,
  stdoutEncoding: utf8,
);

// The program opens the sign-in page of its maker in the browser and waits until the person is
// through, so what is typed there never passes through Obelus.
abstract interface class SigningIn {
  Future<bool> get isDone;

  void cancel();
}

final class _ProgramSigningIn implements SigningIn {
  _ProgramSigningIn(this._process) {
    _process.stdin.close().ignore();
    _process.stdout.drain<void>().ignore();
    _process.stderr.drain<void>().ignore();
  }

  final Process _process;

  @override
  Future<bool> get isDone async => await _process.exitCode == 0;

  @override
  void cancel() => _process.kill();
}

Future<SigningIn> beginSignIn(AssistantProgram assistant, String program) async =>
    _ProgramSigningIn(await startProgram(assistant, program, assistant.signIn));

String capitalize(String word) => '${word[0].toUpperCase()}${word.substring(1)}';
