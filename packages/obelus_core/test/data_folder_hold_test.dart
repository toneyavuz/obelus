import 'dart:convert';
import 'dart:io';

import 'package:obelus_core/obelus_core.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

import 'support/project_fixture.dart';

const _otherObelus = '''
import 'dart:io';

import 'package:obelus_core/obelus_core.dart';

Future<void> main(List<String> arguments) async {
  try {
    final shelf = await ProjectShelf.open(arguments.single);
    stdout.writeln('open');
    await stdin.drain<void>();
    await shelf.close();
  } on ObelusFailure catch (failure) {
    stdout.writeln(failure.code.name);
  }
}
''';

void main() {
  late String folder;
  late File script;

  Future<Process> startAnother() => Process.start(Platform.resolvedExecutable, [
    'run',
    '--packages=${p.join(Directory.current.path, '..', '..', '.dart_tool', 'package_config.json')}',
    script.path,
    p.join(folder, 'data'),
  ]);

  Future<String> firstLineOf(Process process) =>
      process.stdout.transform(utf8.decoder).transform(const LineSplitter()).first;

  setUp(() async {
    folder = await createTemporaryFolder('obelus-hold-');
    script = File(p.join(folder, 'other_obelus.dart'));
    await script.writeAsString(_otherObelus);
  });

  tearDown(() => Directory(folder).delete(recursive: true));

  test('one Obelus at a time writes to a data folder, and it is free when that one ends', () async {
    final first = await startAnother();
    expect(await firstLineOf(first), 'open');

    final second = await startAnother();
    expect(await firstLineOf(second), FailureCode.dataFolderHeld.name);
    expect(await second.exitCode, 0);

    first.kill(ProcessSignal.sigkill);
    await first.exitCode;
    final third = await startAnother();
    expect(await firstLineOf(third), 'open');
    await third.stdin.close();
    expect(await third.exitCode, 0);
  });
}
