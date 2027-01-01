@TestOn('mac-os')
library;

import 'dart:io';

import 'package:obelus_core/obelus_core.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

import 'support/project_fixture.dart';

void main() {
  late String root;
  late TrialBench bench;

  const paths = ['src/main.txt', '.env'];

  setUp(() async {
    root = await createTemporaryFolder('obelus-trial-');
    await writeText(root, 'src/main.txt', 'as it is');
    await writeText(root, '.env', 'KEY=secret');
    await writeText(root, 'node_modules/tool/run.sh', 'echo from the tool');
    bench = TrialBench(root);
  });

  tearDown(() async {
    bench.stop();
    await Directory(root).delete(recursive: true);
  });

  Future<TrialResult> run(
    String command, {
    Map<String, String> files = const {},
    Duration patience = const Duration(seconds: 20),
  }) => bench.run(paths: paths, files: files, command: command, patience: patience);

  test('runs in a copy with its own files and leaves the project alone', () async {
    final result = await run(
      'cat src/main.txt src/extra.txt; sh node_modules/tool/run.sh; echo new > src/main.txt',
      files: {'src/extra.txt': ' and more\n'},
    );
    expect(result.exitCode, 0);
    expect(result.output, 'as it is and more\nfrom the tool\n');
    expect(File(p.join(root, 'src/main.txt')).readAsStringSync(), 'as it is');
    expect(File(p.join(root, 'src/extra.txt')).existsSync(), isFalse);
  });

  test('tells how the command failed', () async {
    final result = await run('echo expected 1 >&2; exit 3');
    expect((result.exitCode, result.output), (3, 'expected 1\n'));
  });

  test('cannot write to the project, read its secrets or reach the network', () async {
    final result = await run(
      'touch "$root/new.txt" node_modules/new.txt; cat "$root/.env"; ls -a | grep env; '
      'curl -sS -m 5 http://1.1.1.1; true',
    );
    expect(File(p.join(root, 'new.txt')).existsSync(), isFalse);
    expect(File(p.join(root, 'node_modules/new.txt')).existsSync(), isFalse);
    expect(result.output, isNot(contains('KEY=secret')));
    expect(result.output, isNot(contains('\n.env')));
    expect('Operation not permitted'.allMatches(result.output), hasLength(greaterThan(2)));
    expect(result.output, contains('curl: ('));
  });

  test('reads nothing of the home folder but the tools', () async {
    final home = Platform.environment['HOME']!;
    final secret = Directory(home).createTempSync('.obelus-test-');
    addTearDown(() => secret.deleteSync(recursive: true));
    File(p.join(secret.path, 'auth.json')).writeAsStringSync('token');
    final result = await run('cat "${secret.path}/auth.json"; ls "$home"; echo end');
    expect(result.output, isNot(contains('token')));
    expect('Operation not permitted'.allMatches(result.output), hasLength(2));
    expect(result.output, endsWith('end\n'));
  });

  test('cannot ask the keychain or look at other programs', () async {
    final result = await run(
      '/usr/bin/security find-generic-password -s obelus-does-not-exist; echo "keychain \$?"; '
      '/bin/ps -axo command= | grep -c dart; true',
    );
    expect(result.output, isNot(contains('keychain 44')));
    expect(result.output, endsWith('\n0\n'));
  });

  test('ends with its command, whatever that left running', () async {
    final watch = Stopwatch()..start();
    final result = await run('sleep 72.25 & (sleep 73.25 > /dev/null 2>&1 &); echo done');
    expect((result.exitCode, result.output), (0, 'done\n'));
    expect(watch.elapsed, lessThan(const Duration(seconds: 5)));
    await until(() async {
      final running = await Process.run('ps', ['-axo', 'command=']);
      final commands = (running.stdout as String).split('\n');
      return !commands.contains('sleep 72.25') && !commands.contains('sleep 73.25');
    });
  });

  test('lets a test talk to a server that it started itself', () async {
    final result = await run('''
/usr/bin/nc -l 127.0.0.1 48213 > heard.txt &
sleep 0.5
echo hello | /usr/bin/nc -w 1 127.0.0.1 48213
wait
cat heard.txt''');
    expect(result.output, 'hello\n');
  });

  test('inherits no keys from the program', () async {
    final names = (await run('env | cut -d= -f1')).output.split('\n').toSet();
    expect(
      names.difference({'HOME', 'PATH', 'GIT_CONFIG_GLOBAL', 'LANG', 'TMPDIR', 'CI', 'NO_COLOR'}),
      {'', 'PWD', 'SHLVL', '_'},
    );
  });

  test('ends a command that never ends, with everything it started', () async {
    final result = await run('sleep 71.25 & sleep 71.25', patience: const Duration(seconds: 1));
    expect(result.exitCode, isNull);
    await until(() async {
      final running = await Process.run('ps', ['-axo', 'command=']);
      return !(running.stdout as String).split('\n').contains('sleep 71.25');
    });
  });

  test('does not begin when it is stopped while the copy is being made', () async {
    final running = run('echo began');
    bench.stop();
    final result = await running;
    expect((result.exitCode, result.output), (null, ''));
  });

  test('refuses files outside the copy', () async {
    for (final path in ['../out.txt', '/tmp/out.txt', 'node_modules/tool/run.sh']) {
      await expectLater(run('true', files: {path: 'x'}), throwsA(isA<ObelusFailure>()));
    }
  });
}
