import 'dart:async';
import 'dart:io';

import 'package:obelus_core/obelus_core.dart';
import 'package:path/path.dart' as p;

const _patience = Duration(seconds: 15);
const _pause = Duration(milliseconds: 10);
const _watcherStart = Duration(milliseconds: 500);

Future<String> createTemporaryFolder(String prefix) async =>
    (await Directory.systemTemp.createTemp(prefix)).resolveSymbolicLinks();

Future<String> git(String root, List<String> arguments, {DateTime? at}) async {
  final date = at?.toUtc().toIso8601String();
  final result = await Process.run(
    'git',
    ['-C', root, ...arguments],
    environment: {
      'GIT_AUTHOR_NAME': 'Reader',
      'GIT_AUTHOR_EMAIL': 'reader@example.com',
      'GIT_COMMITTER_NAME': 'Reader',
      'GIT_COMMITTER_EMAIL': 'reader@example.com',
      'GIT_AUTHOR_DATE': ?date,
      'GIT_COMMITTER_DATE': ?date,
    },
  );
  if (result.exitCode != 0) throw StateError('git ${arguments.join(' ')}: ${result.stderr}');
  return (result.stdout as String).trim();
}

Future<void> initRepository(String root) => git(root, ['init', '--quiet', '--initial-branch=main']);

Future<void> commitAll(String root, String message, {DateTime? at}) async {
  await git(root, ['add', '--all']);
  await git(root, ['commit', '--quiet', '--no-gpg-sign', '-m', message], at: at);
}

Future<void> writeText(String root, String path, String text) async {
  final file = File(p.join(root, path));
  await file.parent.create(recursive: true);
  await file.writeAsString(text, flush: true);
}

Future<void> until(FutureOr<bool> Function() condition) async {
  final waiting = Stopwatch()..start();
  while (!await condition()) {
    if (waiting.elapsed > _patience) throw TimeoutException('the condition never came true');
    await Future<void>.delayed(_pause);
  }
}

final class ProjectFixture {
  ProjectFixture._(this.folder, this.shelf);

  final String folder;
  ProjectShelf shelf;

  static Future<ProjectFixture> start() async {
    final folder = await createTemporaryFolder('obelus-');
    return ProjectFixture._(folder, await _openShelf(folder));
  }

  static Future<ProjectShelf> _openShelf(String folder) =>
      ProjectShelf.open(p.join(folder, 'data'));

  String rootOf(String name) => p.join(folder, name);

  Future<String> project(String name, Map<String, String> files) async {
    final root = rootOf(name);
    await Directory(root).create();
    await initRepository(root);
    for (final MapEntry(key: path, value: text) in files.entries) {
      await writeText(root, path, text);
    }
    return (await shelf.add(root)).id;
  }

  Future<Desk> desk(String id) => shelf.use(id);

  Future<Desk> watchedDesk(String id) async {
    final desk = await shelf.use(id);
    await Future<void>.delayed(_watcherStart);
    return desk;
  }

  Future<void> write(String project, String path, String text) =>
      writeText(rootOf(project), path, text);

  Future<void> delete(String project, String path) => File(p.join(rootOf(project), path)).delete();

  Future<void> commit(String project, String message) => commitAll(rootOf(project), message);

  Future<void> restart() async {
    await shelf.close();
    shelf = await _openShelf(folder);
  }

  Future<void> end() async {
    await shelf.close();
    await Directory(folder).delete(recursive: true);
  }
}
