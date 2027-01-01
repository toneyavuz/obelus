import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

import 'failure.dart';

const _mostLetters = 12000;
const _dependencyFolders = ['node_modules', '.dart_tool', '.venv', 'venv', 'vendor', 'Pods'];

final _secretFile = RegExp(r'(^|/)\.env(\.[^/]*)?$');
final _terminalColor = RegExp('\x1B\\[[0-9;]*m');

// Programs keep what lets them in all over the home folder, so only the places of tools are open.
const _toolFolders = [
  '.bun',
  '.cache',
  '.cargo/bin',
  '.cargo/registry',
  '.deno',
  '.gradle/caches',
  '.gradle/wrapper',
  '.local/bin',
  '.local/share/mise',
  '.local/share/pnpm',
  '.local/share/uv',
  '.m2/repository',
  '.npm/_npx',
  '.nvm',
  '.pub-cache/bin',
  '.pub-cache/git',
  '.pub-cache/global_packages',
  '.pub-cache/hosted',
  '.pyenv',
  '.rbenv',
  '.rustup',
  '.sdkman',
  '.shorebird',
  '.volta',
  '.yarn',
  'go/pkg',
  'Library/pnpm',
];
const _patienceForOutput = Duration(seconds: 2);

// The last rule that fits wins. The two ports are those of Postgres and Redis, where a developer
// keeps data that a trial must not touch.
const _box = r'''
(version 1)
(allow default)
(deny file-write*)
(allow file-write* (subpath (param "BENCH")) (literal "/dev/null") (literal "/dev/tty") (regex #"^/dev/fd/"))
(deny file-read-data (subpath (param "HOME")))
(allow file-read-data (subpath (param "ROOT")) (subpath (param "BENCH")) OPEN)
(deny file-read-data (regex #"/\.env(\.[^/]*)?$"))
(deny mach-lookup (global-name-prefix "com.apple.security") (global-name-prefix "com.apple.SecurityServer"))
(deny process-info* (target others))
(deny network*)
(allow network-bind network-inbound (local ip "localhost:*"))
(allow network-outbound (remote ip "localhost:*"))
(deny network-outbound (remote ip "localhost:5432") (remote ip "localhost:6379"))
(deny appleevent-send)
(deny process-exec (literal "/usr/bin/open") (literal "/usr/bin/osascript") (literal "/bin/launchctl")
  (literal "/bin/ps") (literal "/usr/bin/security"))
''';

final class TrialResult {
  const TrialResult({required this.exitCode, required this.output});

  final int? exitCode;
  final String output;
}

final class TrialBench {
  TrialBench(this.root);

  static final bool isAvailable = Platform.isMacOS;

  final String root;
  Process? _running;
  Object? _latest;

  Future<TrialResult> run({
    required Iterable<String> paths,
    required Map<String, String> files,
    required String command,
    required Duration patience,
  }) async {
    if (!files.keys.every(_isInside)) throw const ObelusFailure(FailureCode.fileNotFound);
    final trial = _latest = Object();
    final shellPath = await _shellPath;
    final folder = await Directory.systemTemp.createTemp('obelus-trial-');
    final bench = await folder.resolveSymbolicLinks();
    try {
      final copy = p.join(bench, 'project');
      await _copy(paths, copy);
      for (final MapEntry(key: path, value: text) in files.entries) {
        final file = File(p.join(copy, path));
        await file.parent.create(recursive: true);
        await file.writeAsString(text);
      }
      await _linkDependencies(paths, copy);
      if (_latest != trial) return const TrialResult(exitCode: null, output: '');
      return await _start(
        command,
        bench: bench,
        copy: copy,
        shellPath: shellPath,
        patience: patience,
      );
    } finally {
      await folder.delete(recursive: true);
    }
  }

  void stop() {
    _latest = null;
    if (_running case final running?) unawaited(_end(running));
  }

  static bool _isInside(String path) {
    final steps = p.posix.split(p.posix.normalize(path));
    return !p.posix.isAbsolute(path) &&
        steps.first != '..' &&
        !steps.any(_dependencyFolders.contains);
  }

  Future<void> _copy(Iterable<String> paths, String copy) async {
    await Directory(copy).create();
    final folders = {for (final path in paths) p.dirname(path)};
    for (final folder in folders) {
      await Directory(p.join(copy, folder)).create(recursive: true);
    }
    for (final path in paths.where((path) => !_secretFile.hasMatch(path))) {
      final file = File(p.join(root, path));
      if (await file.exists()) await file.copy(p.join(copy, path));
    }
  }

  Future<void> _linkDependencies(Iterable<String> paths, String copy) async {
    for (final folder in {'.', for (final path in paths) p.dirname(path)}) {
      for (final name in _dependencyFolders) {
        final source = Directory(p.join(root, folder, name));
        final target = p.normalize(p.join(copy, folder, name));
        if (await source.exists() && !await Directory(target).exists()) {
          await Link(target).create(source.path);
        }
      }
    }
  }

  Future<TrialResult> _start(
    String command, {
    required String bench,
    required String copy,
    required String shellPath,
    required Duration patience,
  }) async {
    final home = Platform.environment['HOME']!;
    final open = [
      for (final folder in {
        ..._toolFolders.map((folder) => p.join(home, folder)),
        ..._toolsIn(shellPath, home),
      })
        '(subpath ${jsonEncode(folder)})',
    ];
    final process = _running = await Process.start(
      '/usr/bin/perl',
      [
        ...['-e', 'setpgrp(0, 0); exec @ARGV or exit 127'],
        '/usr/bin/sandbox-exec',
        for (final (name, folder) in [
          ('BENCH', bench),
          ('ROOT', await Directory(root).resolveSymbolicLinks()),
          ('HOME', home),
        ]) ...['-D', '$name=$folder'],
        ...['-p', _box.replaceFirst('OPEN', open.join(' '))],
        ...['/bin/sh', '-c', command],
      ],
      workingDirectory: copy,
      environment: {
        'HOME': home,
        'PATH': shellPath,
        'LANG': 'en_US.UTF-8',
        'TMPDIR': bench,
        'GIT_CONFIG_GLOBAL': '/dev/null',
        'CI': '1',
        'NO_COLOR': '1',
      },
      includeParentEnvironment: false,
    );
    await process.stdin.close();
    final output = StringBuffer();
    final reading = [
      for (final stream in [process.stdout, process.stderr])
        stream.transform(const Utf8Decoder(allowMalformed: true)).forEach(output.write),
    ].wait;
    var isEnded = false;
    final clock = Timer(patience, () {
      isEnded = true;
      unawaited(_end(process));
    });
    final exitCode = await process.exitCode;
    clock.cancel();
    _endGroup(process);
    await reading.timeout(_patienceForOutput, onTimeout: () => const []);
    if (_running == process) _running = null;
    return TrialResult(
      exitCode: isEnded || exitCode < 0 ? null : exitCode,
      output: _endOf(output.toString().replaceAll(_terminalColor, '')),
    );
  }

  static String _endOf(String output) =>
      output.length <= _mostLetters ? output : output.substring(output.length - _mostLetters);

  static Future<void> _end(Process process) async {
    final list = await Process.run('/bin/ps', ['-axo', 'pid=,ppid=']);
    final parentOf = {
      for (final line in LineSplitter.split(list.stdout as String))
        if (line.trim().split(RegExp(r'\s+')) case [final pid, final parent])
          int.parse(pid): int.parse(parent),
    };
    final family = {process.pid};
    for (var count = 0; count != family.length;) {
      count = family.length;
      family.addAll([
        for (final MapEntry(key: pid, value: parent) in parentOf.entries)
          if (family.contains(parent)) pid,
      ]);
    }
    for (final pid in family) {
      Process.killPid(pid, ProcessSignal.sigkill);
    }
    _endGroup(process);
  }

  static void _endGroup(Process process) => Process.killPid(-process.pid, ProcessSignal.sigkill);

  // A tool that somebody put into a folder of their own, such as ~/dev/flutter/bin.
  static Iterable<String> _toolsIn(String shellPath, String home) sync* {
    for (final folder in shellPath.split(':').where((folder) => p.isWithin(home, folder))) {
      yield folder;
      final tool = p.dirname(folder);
      if (p.basename(folder) != 'bin') continue;
      final isHidden = p.split(p.relative(tool, from: home)).first.startsWith('.');
      if (p.isWithin(home, tool) && !isHidden) yield tool;
    }
  }
}

final Future<String> _shellPath = _askShellForPath();

Future<String> _askShellForPath() async {
  final own = Platform.environment['PATH'] ?? '';
  final shell = Platform.environment['SHELL'];
  if (shell == null) return own;
  try {
    final answer = await Process.run(shell, ['-lic', r'printf "\n%s" "$PATH"']);
    final path = (answer.stdout as String).split('\n').last.trim();
    return path.contains('/') ? path : own;
  } on ProcessException {
    return own;
  }
}
