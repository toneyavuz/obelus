import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

import 'failure.dart';
import 'text-code.dart';

const _usualPlaces = [
  '/opt/homebrew/bin/git',
  '/usr/local/bin/git',
  '/usr/bin/git',
  r'C:\Program Files\Git\cmd\git.exe',
];

String _findGit() {
  final name = Platform.isWindows ? 'git.exe' : 'git';
  final folders = (Platform.environment['PATH'] ?? '').split(Platform.isWindows ? ';' : ':');
  final candidates = [
    for (final folder in folders)
      if (folder.isNotEmpty) '$folder${Platform.pathSeparator}$name',
    ..._usualPlaces,
  ];
  return candidates.firstWhere((path) => File(path).existsSync(), orElse: () => name);
}

final gitProgram = _findGit();

final class GitFailure implements Exception {
  const GitFailure(this.exitCode, this.message);

  final int exitCode;
  final String message;

  @override
  String toString() => 'git ended with $exitCode: $message';
}

final class Git {
  const Git(this.root, {this.options = const []});

  final String root;
  final List<String> options;

  Future<String> read(List<String> arguments) async {
    final result = await Process.run(
      gitProgram,
      ['-C', root, ...options, ...arguments],
      stdoutEncoding: null,
      stderrEncoding: null,
    );
    if (result.exitCode != 0) {
      throw GitFailure(result.exitCode, decodeText(result.stderr as List<int>).trim());
    }
    return decodeText(result.stdout as List<int>);
  }

  Future<String?> ask(List<String> arguments) async {
    try {
      return (await read(arguments)).trimRight();
    } on GitFailure {
      return null;
    }
  }

  Future<String> feed(List<String> arguments, String input) async {
    final process = await Process.start(gitProgram, ['-C', root, ...options, ...arguments]);
    process.stdin.add(utf8.encode(input));
    final closing = process.stdin.close().catchError((Object _) {});
    final (output, _, _) = await (
      process.stdout.fold(<int>[], (all, part) => all..addAll(part)),
      process.stderr.drain<void>(),
      closing,
    ).wait;
    return decodeText(output);
  }
}

Future<String> projectRootOf(String folder) async {
  final String absolute;
  try {
    absolute = await Directory(p.absolute(folder)).resolveSymbolicLinks();
  } on FileSystemException {
    throw const ObelusFailure(FailureCode.folderNotFound);
  }
  try {
    return await Git(absolute).ask(['rev-parse', '--show-toplevel']) ?? absolute;
  } on ProcessException {
    throw const ObelusFailure(FailureCode.gitMissing);
  }
}
