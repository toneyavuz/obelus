import 'dart:io';

import 'package:obelus_core/obelus_core.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

import 'support/failure_matcher.dart';
import 'support/project_fixture.dart';

const file = 'src/main.ts';
const source = 'const port = 3001;\nstart(port);\n';

void main() {
  late ProjectFixture obelus;
  late Desk desk;

  setUp(() async {
    obelus = await ProjectFixture.start();
    final id = await obelus.project('shop', {
      file: source,
      '.gitignore': '.env\n',
      '.env': 'KEY=1',
    });
    desk = await obelus.desk(id);
  });

  tearDown(() => obelus.end());

  File onDisk() => File(p.join(obelus.rootOf('shop'), file));

  Future<Note> note({LineRange? lines = const LineRange(2, 2), List<String>? replacement}) =>
      desk.addNote(path: file, text: 'Beklemeli.', lines: lines, replacement: replacement);

  group('files', () {
    test('lists the project without the files git ignores', () {
      expect(desk.files.map((entry) => entry.path), [file, '.gitignore']);
    });

    test('believes the project about which files are generated', () async {
      final api = await obelus.desk(
        await obelus.project('api', {
          '.gitattributes': 'lib/client/** linguist-generated\n',
          'lib/client/sale.ts': 'export {};\n',
          'lib/own.ts': 'export {};\n',
          'sdk/.openapi-generator/FILES': 'doc/Sale.md\n',
          'sdk/doc/Sale.md': '# Sale\n',
          'sdk/notes.md': '# Notes\n',
        }),
      );
      final kinds = {for (final entry in api.files) entry.path: entry.kind};
      expect(kinds['lib/client/sale.ts'], FileKind.generated);
      expect(kinds['sdk/doc/Sale.md'], FileKind.generated);
      expect(kinds['lib/own.ts'], FileKind.text);
      expect(kinds['sdk/notes.md'], FileKind.text);
    });

    test('serves a listed file and nothing beside the project', () async {
      expect((await desk.readFile(file)).text, source);
      for (final path in ['.env', '../data/projects.json', '/etc/hosts']) {
        await expectLater(desk.readFile(path), failsWith(FailureCode.fileNotFound));
      }
    });

    test('tells when a file changes on disk, and moves its notes along', () async {
      await obelus.watchedDesk(desk.project.id);
      final changes = <DeskChange>{};
      desk.changes.listen(changes.add);
      await note();
      await obelus.write('shop', file, '// entry point\n$source');
      await until(() => desk.notes.single.anchor?.range == const LineRange.single(3));
      expect(changes, containsAll([DeskChange.files, DeskChange.notes]));
    });
  });

  test('keeps what it knows when the folder of the project disappears', () async {
    await Directory(obelus.rootOf('shop')).delete(recursive: true);
    await desk.recheck();
    expect(desk.files, hasLength(2));
  });

  group('standings', () {
    Standing? standing([String path = file]) => desk.standings[path];

    Future<void> change(String text, [String path = file]) async {
      await obelus.write('shop', path, text);
      await desk.recheck();
    }

    Future<void> approve([String path = file]) async => desk.approve([await desk.readFile(path)]);

    test('call nothing changed that the person never approved', () async {
      expect((standing(), standing('.gitignore')), (Standing.unreviewed, Standing.unreviewed));
      await change('const port = 3002;\nstart(port);\n');
      await change('new\n', 'src/new.ts');
      expect((standing(), standing('src/new.ts')), (Standing.unreviewed, Standing.unreviewed));
      expect(await desk.changesOf(file), isNull);
    });

    test(
      'hold an approval until the file changes, and take it back up with the same text',
      () async {
        await approve();
        expect(standing(), Standing.reviewed);
        await change('const port = 3002;\nstart(port);\n');
        expect(standing(), Standing.changed);
        final seen = (await desk.changesOf(file))!.single;
        expect(seen.lines, const LineRange.single(1));
        expect(seen.before, ['const port = 3001;']);
        await change(source);
        expect(standing(), Standing.reviewed);
        expect(await desk.changesOf(file), isNull);
      },
    );

    test('approve what the person saw, not what came after it', () async {
      final seen = await desk.readFile(file);
      await change('start(1);\n');
      await desk.approve([seen]);
      expect(standing(), Standing.changed);
    });

    test('go back to the approval before when one is taken back', () async {
      await approve();
      await change('start(1);\n');
      await approve();
      await desk.withdrawApproval(file);
      expect(standing(), Standing.changed);
      expect((await desk.changesOf(file))!, isNotEmpty);
      await desk.withdrawApproval(file);
      expect(standing(), Standing.unreviewed);
    });

    test('keep every review with what had changed since the one before', () async {
      expect(await desk.reviewsOf(file), isEmpty);
      await approve();
      await change('const port = 3002;\nstart(port);\n');
      await approve();
      await change('const port = 3003;\nstart(port);\n');
      await obelus.restart();
      desk = await obelus.desk(desk.project.id);
      final [first, second] = await desk.reviewsOf(file);
      expect(first.content.text, source);
      expect(first.changes, isEmpty);
      expect(second.content.text, 'const port = 3002;\nstart(port);\n');
      expect(second.changes.single.before, ['const port = 3001;']);
      expect(second.at.isBefore(first.at), isFalse);
      expect(standing(), Standing.changed);
      expect((await desk.changesOf(file))!.single.before, ['const port = 3002;']);
      await approve();
      expect(await desk.reviewsOf(file), hasLength(3));
    });

    test('tell which approved files are gone, until the person agrees', () async {
      await obelus.delete('shop', '.gitignore');
      await desk.recheck();
      expect(desk.goneFiles, isEmpty);
      await approve();
      await obelus.delete('shop', file);
      await desk.recheck();
      expect(desk.goneFiles, [file]);
      await desk.approveGone([file]);
      expect(desk.goneFiles, isEmpty);
    });

    test('follow a file that was moved as it is', () async {
      await approve();
      await obelus.delete('shop', file);
      await desk.recheck();
      await obelus.write('shop', 'lib/start.ts', source);
      await desk.recheck();
      expect(desk.standings['lib/start.ts'], Standing.reviewed);
      expect(desk.goneFiles, isEmpty);
      expect(await desk.reviewsOf('lib/start.ts'), hasLength(1));
    });

    test('follow a file that was moved while the program was closed', () async {
      await approve();
      await obelus.restart();
      await obelus.delete('shop', file);
      await obelus.write('shop', 'lib/start.ts', source);
      desk = await obelus.desk(desk.project.id);
      expect(desk.standings['lib/start.ts'], Standing.reviewed);
      expect(desk.goneFiles, isEmpty);
    });

    test('stay behind when it is unclear where the file went', () async {
      await approve();
      await obelus.delete('shop', file);
      await obelus.write('shop', 'lib/start.ts', source);
      await obelus.write('shop', 'lib/begin.ts', source);
      await desk.recheck();
      expect(desk.standings['lib/start.ts'], Standing.unreviewed);
      expect(desk.goneFiles, [file]);
    });

    test('are there again after a restart', () async {
      await approve();
      await obelus.restart();
      await obelus.write('shop', file, 'start(1);\n');
      desk = await obelus.desk(desk.project.id);
      expect(standing(), Standing.changed);
      expect((await desk.changesOf(file))!.single.before, ['const port = 3001;', 'start(port);']);
    });
  });

  group('visits and stories', () {
    test('are kept with the version of the file that was talked about', () async {
      final FileContent(:hash) = await desk.readFile(file);
      await desk.visit(file, hash);
      expect(desk.visits[file]?.hash, hash);
    });

    test('are known in the order they were made', () async {
      for (final path in ['b.ts', 'c.ts', 'a.ts']) {
        await desk.visit(path, 'any');
      }
      expect(desk.lastVisited(2), ['c.ts', 'a.ts']);
      expect(desk.lastVisited(9), ['b.ts', 'c.ts', 'a.ts']);
    });

    test('keep the longer telling of a story in place of the shorter one', () async {
      const start = Story(
        title: 'Gün sonu',
        example: 'Ayşe',
        stops: [Stop(path: file, title: 'Başlar', lines: LineRange(1, 2))],
      );
      await desk.putStory(start);
      await desk.putStory(start.withStops(const [Stop(path: file, title: 'Biter')]));
      await obelus.restart();
      desk = await obelus.desk(desk.project.id);
      final story = desk.stories.single;
      expect(story.stops.map((stop) => (stop.title, stop.lines)), [
        ('Başlar', const LineRange(1, 2)),
        ('Biter', null),
      ]);
    });
  });

  test('remembers how the last talk ended', () async {
    await desk.keepTalk(const [
      TalkLine(text: 'devam', isReviewer: true),
      TalkLine(
        text: 'Burada açılıyor.',
        isReviewer: false,
        place: (path: file, lines: LineRange(1, 2)),
      ),
      TalkLine(text: 'Sırada has hesabı var.', isReviewer: false),
    ]);
    await obelus.restart();
    desk = await obelus.desk(desk.project.id);
    final TalkEnd(:at, :lines) = desk.lastTalk!;
    expect(DateTime.now().difference(at), lessThan(const Duration(minutes: 1)));
    expect(lines.map((line) => (line.text, line.isReviewer, line.place)), [
      ('devam', true, null),
      ('Burada açılıyor.', false, (path: file, lines: const LineRange(1, 2))),
      ('Sırada has hesabı var.', false, null),
    ]);
  });

  test('keeps in mind what the person said once, until it is no longer wanted', () async {
    await desk.remember('Say mağaza, never dükkân.');
    await desk.remember('There is no campaign screen yet.');
    await desk.remember('Say mağaza, never dükkân.');
    await obelus.restart();
    desk = await obelus.desk(desk.project.id);
    expect(desk.memories, ['Say mağaza, never dükkân.', 'There is no campaign screen yet.']);
    await desk.forget('Say mağaza, never dükkân.');
    await obelus.restart();
    desk = await obelus.desk(desk.project.id);
    expect(desk.memories, ['There is no campaign screen yet.']);
  });

  test('reads a record from before the talk and the memories were kept', () {
    final record = readRecord({
      'notes': <Object?>[],
      'visits': <String, Object?>{},
      'stories': <Object?>[],
    });
    expect(record.lastTalk, isNull);
    expect(record.memories, isEmpty);
    expect(writeRecord(record), isNot(contains('lastTalk')));
  });

  group('new code', () {
    test('changes nothing until it is wanted, and can be taken back', () async {
      final Note(:id) = await note(replacement: ['await start(port);', 'log();']);
      expect(await onDisk().readAsString(), source);
      await desk.turnNewCode(id);
      expect(await onDisk().readAsString(), 'const port = 3001;\nawait start(port);\nlog();\n');
      expect(desk.notes.single.newCode?.isApplied, isTrue);
      expect(desk.notes.single.anchor?.range, const LineRange(2, 3));
      await desk.turnNewCode(id);
      expect(await onDisk().readAsString(), source);
      expect(desk.notes.single.newCode?.isApplied, isFalse);
    });

    test('finds its lines after the file moved, also to take them back', () async {
      final Note(:id) = await note(replacement: ['await start(port);']);
      await obelus.write('shop', file, '// entry point\n$source');
      await desk.turnNewCode(id);
      expect(
        await onDisk().readAsString(),
        '// entry point\nconst port = 3001;\nawait start(port);\n',
      );
      await obelus.write('shop', file, 'const port = 3001;\nawait start(port);\nstop();\n');
      await desk.turnNewCode(id);
      expect(await onDisk().readAsString(), 'const port = 3001;\nstart(port);\nstop();\n');
    });

    test('does not overwrite lines that were rewritten since', () async {
      final Note(:id) = await note(replacement: ['await start(port);']);
      await obelus.write('shop', file, 'const port = 3001;\nlaunch(port);\n');
      await expectLater(desk.turnNewCode(id), failsWith(FailureCode.codeChanged));
      expect(await onDisk().readAsString(), 'const port = 3001;\nlaunch(port);\n');
    });

    test('refuses a file whose other letters it would spoil', () async {
      final Note(:id) = await note(replacement: ['await start(port);']);
      final latin = [...source.codeUnits, 0x2f, 0x2f, 0xfe, 0x0a];
      await onDisk().writeAsBytes(latin);
      await expectLater(desk.turnNewCode(id), failsWith(FailureCode.notUtf8));
      expect(await onDisk().readAsBytes(), latin);
    });

    test('keeps the mark some editors put at the start of a file', () async {
      await obelus.write('shop', file, '\uFEFF$source');
      final Note(:id) = await note(replacement: ['await start(port);']);
      await desk.turnNewCode(id);
      expect((await onDisk().readAsBytes()).take(3), [0xEF, 0xBB, 0xBF]);
      expect(await onDisk().readAsString(), contains('await start(port);'));
    });

    test('needs lines that exist', () async {
      await expectLater(
        note(lines: null, replacement: ['x']),
        failsWith(FailureCode.newCodeNeedsLines),
      );
      await expectLater(
        note(lines: const LineRange(90, 91)),
        failsWith(FailureCode.linesOutsideFile),
      );
    });
  });

  test('describes the notes as a task, without the code that is already written', () async {
    await note(replacement: ['await start(port);']);
    await desk.addNote(path: file, text: 'Port ayarlardan gelmeli.');
    expect(describeNotes(desk.notes), '''
- `src/main.ts:2`
  Beklemeli.
  ```
  await start(port);
  ```
- `src/main.ts`
  Port ayarlardan gelmeli.''');
    await desk.turnNewCode(desk.notes.first.id);
    expect(describeNotes(desk.notes), isNot(contains('```')));
    await desk.removeNote(desk.notes.first.id);
    expect(desk.notes.single.text, 'Port ayarlardan gelmeli.');
  });

  group('what the person approved', () {
    Future<Desk> shop(Map<String, String> files) async =>
        obelus.desk(await obelus.project('till', files));

    Future<void> change(Desk desk, String path, String text) async {
      await obelus.write('till', path, text);
      await desk.recheck();
    }

    test('is kept when two approvals come at the same moment', () async {
      final till = await shop({'a.ts': 'a\n', 'b.ts': 'b\n'});
      await change(till, 'a.ts', 'same\n');
      await change(till, 'b.ts', 'same\n');
      final contents = [await till.readFile('a.ts'), await till.readFile('b.ts')];
      await Future.wait([
        for (final content in contents) till.approve([content]),
      ]);
      expect(till.standings, {'a.ts': Standing.reviewed, 'b.ts': Standing.reviewed});
    });

    test('is kept when another approval is taken back at the same moment', () async {
      final till = await shop({'a.ts': 'one\ntwo\n', 'b.ts': 'b\n'});
      await till.approve([await till.readFile('b.ts')]);
      final content = await till.readFile('a.ts');
      await Future.wait([
        till.withdrawApproval('b.ts'),
        till.approve([content]),
      ]);
      expect(till.standings, {'a.ts': Standing.reviewed, 'b.ts': Standing.unreviewed});
      await change(till, 'a.ts', 'one\nTWO\n');
      expect((await till.changesOf('a.ts'))!.single.before, ['two']);
    });

    test('waits again when the file is no longer one to read', () async {
      final till = await shop({'a.ts': 'a\n'});
      await till.approve([await till.readFile('a.ts')]);
      await change(till, 'a.ts', '// @generated\nb\n');
      expect(till.standings, {'a.ts': Standing.changed});
    });

    test('shows no change in a first line that begins with a byte order mark', () async {
      final till = await shop({'a.cs': '\uFEFFone\ntwo\n'});
      await till.approve([await till.readFile('a.cs')]);
      await change(till, 'a.cs', '\uFEFFone\nTWO\n');
      expect((await till.changesOf('a.cs'))!.single.before, ['two']);
    });
  });

  test('opens a project in which nothing is to be read yet', () async {
    final id = await obelus.project('new', {'logo.svg': '<svg/>'});
    expect((await obelus.desk(id)).standings, isEmpty);
  });

  test('opens a project whose list of generated files was deleted', () async {
    const list = 'sdk/.openapi-generator/FILES';
    final id = await obelus.project('api', {list: 'doc/Sale.md\n', 'own.ts': 'own\n'});
    await obelus.commit('api', 'first');
    await obelus.delete('api', list);
    expect((await obelus.desk(id)).standings.keys, ['own.ts']);
  });

  test('takes no new code for the line behind the last one', () async {
    await expectLater(
      note(lines: const LineRange(2, 3), replacement: ['x']),
      failsWith(FailureCode.linesOutsideFile),
    );
  });

  test('puts no old code back over what the person wrote into long new code', () async {
    final code = List.generate(300, (index) => 'line($index);');
    final written = await note(replacement: code);
    await desk.turnNewCode(written.id);
    final text = await onDisk().readAsString();
    await onDisk().writeAsString(text.replaceFirst('line(280);', 'mine();'));
    await desk.recheck();
    await expectLater(desk.turnNewCode(written.id), failsWith(FailureCode.codeChanged));
    expect(await onDisk().readAsString(), contains('mine();'));
  });
}
