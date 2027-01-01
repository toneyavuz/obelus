import 'dart:io';

import 'package:args/args.dart';
import 'package:obelus_core/obelus_core.dart';
import 'package:path/path.dart' as p;

const _version = String.fromEnvironment('OBELUS_VERSION', defaultValue: 'development');

const _usage = '''
Walk through a code base together with an AI assistant, talking aloud.

Usage:
  obelus [folder]         open the project in this folder, or in the one you name
  obelus notes [folder]   print the notes of the project, for example as a task for a coding agent
''';

String _explain(ObelusFailure failure) => switch (failure.code) {
  FailureCode.folderNotFound => 'there is no such folder',
  FailureCode.gitMissing => 'git is not installed, get it from https://git-scm.com',
  _ => failure.toString(),
};

final class _Wrong implements Exception {
  const _Wrong(this.message);

  final String message;
}

(String, List<String>) _starter(String dataFolder) {
  final own = File(Platform.resolvedExecutable).parent.path;
  if (!Platform.isMacOS) {
    final name = Platform.isWindows ? 'obelus-app.exe' : 'obelus-app';
    return (p.normalize(p.join(own, '..', name)), const []);
  }
  final isChosen = Platform.environment.containsKey(dataFolderVariable);
  return (
    'open',
    [
      if (isChosen) ...['-n', '--env', '$dataFolderVariable=$dataFolder'],
      '-a',
      p.normalize(p.join(own, '..', '..')),
    ],
  );
}

Future<ObelusClient> _start(String dataFolder) async {
  final (program, arguments) = _starter(dataFolder);
  await Process.start(program, arguments, mode: ProcessStartMode.detached);
  return await ObelusClient.waitForRunning(dataFolder) ??
      (throw const _Wrong('Obelus did not start.'));
}

Future<void> _open(String? named, String dataFolder) async {
  final root = await _projectIn(named);
  final client = await ObelusClient.findRunning(dataFolder) ?? await _start(dataFolder);
  await client.show(root);
  stdout.writeln(
    root == null
        ? 'Obelus is open. Name a folder to walk through the project in it.'
        : '${p.basename(root)} is open in Obelus.',
  );
}

Future<String?> _projectIn(String? named) async {
  final root = await projectRootOf(named ?? Directory.current.path);
  final isMeant = named != null || Directory(p.join(root, '.git')).existsSync();
  return isMeant ? root : null;
}

Future<void> _printNotes(String? named, String dataFolder) async {
  final project = await projectAt(named ?? Directory.current.path);
  final store = await ReviewStore.open(recordFileOf(dataFolder, project.id));
  stdout.writeln(store.notes.isEmpty ? 'No notes yet.' : describeNotes(store.notes));
}

Future<void> _run(List<String> arguments) async {
  final parser = ArgParser()
    ..addFlag('version', negatable: false)
    ..addFlag('help', abbr: 'h', negatable: false);
  final ArgResults options;
  try {
    options = parser.parse(arguments);
  } on FormatException catch (error) {
    throw _Wrong('${error.message} Run it with --help to see what it knows.');
  }
  if (options.flag('help')) return stdout.write(_usage);
  if (options.flag('version')) return stdout.writeln(_version);
  final dataFolder = dataFolderOf(Platform.environment);
  final command = options.rest.elementAtOrNull(0);
  return command == 'notes'
      ? _printNotes(options.rest.elementAtOrNull(1), dataFolder)
      : _open(command, dataFolder);
}

Future<void> main(List<String> arguments) async {
  try {
    await _run(arguments);
  } on _Wrong catch (wrong) {
    stderr.writeln('Obelus: ${wrong.message}');
    exitCode = 1;
  } on ObelusFailure catch (failure) {
    stderr.writeln('Obelus: ${_explain(failure)}');
    exitCode = 1;
  } on SocketException {
    stderr.writeln('Obelus was closed.');
    exitCode = 1;
  }
}
