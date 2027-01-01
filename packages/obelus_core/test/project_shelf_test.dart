import 'dart:io';

import 'package:obelus_core/obelus_core.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

import 'support/failure_matcher.dart';
import 'support/project_fixture.dart';

const file = 'src/main.ts';

void main() {
  late ProjectFixture obelus;
  late String shop;

  setUp(() async {
    obelus = await ProjectFixture.start();
    shop = await obelus.project('shop', {file: 'start();\n'});
  });

  tearDown(() => obelus.end());

  Future<Desk> desk([String? project]) => obelus.desk(project ?? shop);

  test('opens any folder', () async {
    final plain = obelus.rootOf('plain');
    for (final path in ['src/main.ts', 'node_modules/left/index.js', '.gitignore', 'secret.txt']) {
      await writeText(plain, path, path == '.gitignore' ? 'secret.txt\n' : 'start();\n');
    }
    final project = await obelus.shelf.add(plain);
    final opened = await desk(project.id);
    expect(project.name, 'plain');
    expect(opened.files.map((entry) => entry.path), ['src/main.ts', '.gitignore']);
    expect(Directory(p.join(plain, '.git')).existsSync(), isFalse);
    await expectLater(obelus.shelf.add('/no/such/folder'), failsWith(FailureCode.folderNotFound));
    expect((await obelus.shelf.add(p.join(obelus.rootOf('shop'), 'src'))).id, shop);
  });

  test('keeps the notes and visits of two projects apart', () async {
    final site = await obelus.project('site', {file: 'start();\n'});
    await (await desk()).addNote(path: file, text: 'Neden?');
    await (await desk(site)).visit(file, 'a1');

    expect((await desk()).notes, hasLength(1));
    expect((await desk()).visits, isEmpty);
    expect((await desk(site)).notes, isEmpty);
    expect((await desk(site)).visits.keys, [file]);
  });

  test('remembers the projects and their notes after a restart, the last one used first', () async {
    final site = await obelus.project('site', {file: 'start();\n'});
    await (await desk()).addNote(path: file, text: 'Neden?');
    await obelus.shelf.remember(shop);
    await obelus.restart();
    expect(obelus.shelf.projects.map((project) => project.id), [shop, site]);
    expect((await desk()).notes.single.text, 'Neden?');
  });

  test('takes a project off the list without touching its notes', () async {
    await (await desk()).addNote(path: file, text: 'Neden?');
    await obelus.shelf.forget(shop);
    expect(obelus.shelf.projects, isEmpty);
    await obelus.shelf.add(obelus.rootOf('shop'));
    expect((await desk()).notes, hasLength(1));
  });

  test('says that the folder of a project is gone', () async {
    await Directory(obelus.rootOf('shop')).delete(recursive: true);
    await expectLater(desk(), failsWith(FailureCode.projectGone));
  });

  test('opens the other projects when the record of one cannot be read', () async {
    final site = await obelus.project('site', {file: 'start();\n'});
    final record = File(recordFileOf(obelus.shelf.dataFolder, shop).path);
    await record.create(recursive: true);
    await record.writeAsString('{"notes": 1}');
    await expectLater(desk(), failsWith(FailureCode.recordBroken));
    expect(await record.readAsString(), '{"notes": 1}');
    expect((await desk(site)).files, isNotEmpty);
  });
}
