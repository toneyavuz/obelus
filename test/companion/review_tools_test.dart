import 'package:flutter_test/flutter_test.dart';
import 'package:obelus/companion/companion.dart';
import 'package:obelus/companion/trial-keeper.dart';
import 'package:obelus/project/project-provider.dart';
import 'package:obelus/walk/walk.dart';
import 'package:obelus_core/obelus_core.dart';

import '../../packages/obelus_core/test/support/project_fixture.dart';
import '../support/app_fixture.dart';

const files = {'src/main.ts': 'open();\nclose();\n', 'src/sale.ts': 'one\ntwo\nthree\n'};

const endOfDay = {
  'title': 'Gün sonu',
  'example': 'Ayşe iki kahve alıyor',
  'stops': [
    {'path': 'src/main.ts', 'title': 'Başlar', 'start_line': 1, 'end_line': 2},
    {'path': 'src/sale.ts', 'title': 'Toplanır'},
  ],
};

void main() {
  late AppFixture app;

  Walk? walk() => app.container.read(walkProvider);

  setUp(() async {
    app = await AppFixture.start();
    await app.project('shop', files);
    await app.ask('başlayalım');
  });

  tearDown(() => app.end());

  test('walk through a story and light its stops', () async {
    final answer = await app.use('plan_walk', endOfDay);
    expect(answer, contains('You are at stop 1 of 2, "Başlar".'));
    expect(answer, contains('1 open();'));
    await until(() => app.container.read(companionLightProvider) == const LineRange(1, 2));
    expect(app.openPath, 'src/main.ts');
    expect(app.container.read(roomProvider).room, Room.code);

    expect(await app.use('go_to_stop', {'stop': 2}), contains('2 two'));
    await until(() => app.openPath == 'src/sale.ts');
    expect(walk()?.index, 1);
    expect(await app.use('go_to_stop', {'stop': 3}), 'the walk has stops 1-2');
  });

  test('make a story longer without leaving the stop', () async {
    await app.use('plan_walk', endOfDay);
    await until(() => walk() != null);
    await app.use('add_stops', {
      'stops': [
        {'path': 'src/main.ts', 'title': 'Biter'},
      ],
    });
    expect(walk()?.story.stops.map((stop) => stop.title), ['Başlar', 'Toplanır', 'Biter']);
    expect(walk()?.index, 0);
    expect(app.container.read(storiesProvider).single.stops, hasLength(3));
  });

  test('light lines, say the words and write the values together', () async {
    await app.use('open_file', {'path': 'src/sale.ts'});
    await app.use('show', {
      'start_line': 2,
      'end_line': 3,
      'say': 'Toplam burada çıkıyor.',
      'values': [
        {'line': 2, 'value': 'total = 90.3'},
      ],
    });
    await until(() => app.performed.isNotEmpty);
    expect(app.performed, ['Toplam burada çıkıyor.']);
    expect(app.container.read(companionLightProvider), const LineRange(2, 3));
    expect(app.container.read(exampleValuesProvider), {2: 'total = 90.3'});
  });

  test('refuse lines that the file does not have', () async {
    await app.use('open_file', {'path': 'src/sale.ts'});
    expect(
      await app.use('show', {'start_line': 3, 'end_line': 4, 'say': 'Burada.'}),
      'src/sale.ts has lines 1-3',
    );
    expect(
      await app.use('show', {
        'start_line': 1,
        'end_line': 1,
        'say': 'Burada.',
        'values': [
          {'line': 9, 'value': 'x'},
        ],
      }),
      'src/sale.ts has lines 1-3',
    );
  });

  test('remember a file as talked about once words were said about its lines', () async {
    app.voice.isInstant = true;
    await app.use('open_file', {'path': 'src/sale.ts'});
    await until(() => app.openPath == 'src/sale.ts');
    expect(app.desk.visits, isEmpty);
    await app.use('show', {'start_line': 1, 'end_line': 1, 'say': 'Satış.'});
    await until(() => app.desk.visits.containsKey('src/sale.ts'));
  });

  test('list only what lies in the named folder', () async {
    await app.project('till', {'src/sale/open.ts': '1', 'src/sale-report/day.ts': '2'});
    Future<String> list(String folder) =>
        app.use('list_files', {'standing': 'unreviewed', 'folder': folder});
    expect(await list('src/sale'), 'unreviewed: 1\nsrc/sale/open.ts, 1 lines');
    expect(await list('src/'), startsWith('unreviewed: 2'));
    expect(await list('.'), startsWith('unreviewed: 2'));
    expect(await list('src/cash'), 'the project has no folder src/cash');
    expect(
      await app.use('list_files', {'standing': 'seen'}),
      'standing is changed, reviewed or unreviewed',
    );
  });

  test('tell what changed, with the old lines', () async {
    await app.desk.approve([for (final path in files.keys) await app.desk.readFile(path)]);
    await app.projects.write('shop', 'src/sale.ts', 'one\nTWO\nthree\nfour\n');
    await app.projects.write('shop', 'src/new.ts', 'new\n');
    await app.projects.delete('shop', 'src/main.ts');
    await app.desk.recheck();
    expect(
      await app.use('list_files', {'standing': 'changed'}),
      'changed: 1\nsrc/sale.ts, 4 lines\nDeleted: 1\nsrc/main.ts',
    );
    expect(
      await app.use('read_change', {'path': 'src/sale.ts'}),
      '<change path="src/sale.ts">\n'
      'lines 2 took the place of:\n- two\nlines 4 are new\n</change>',
    );
    expect(await app.use('list_files', {'standing': 'unreviewed'}), contains('src/new.ts'));
    expect(
      await app.use('approve', {
        'paths': ['src/main.ts', 'src/sale.ts'],
      }),
      'Written down. Changed files that still wait: 0.',
    );
    expect(app.desk.goneFiles, isEmpty);
    expect(
      await app.use('read_history', {'path': 'src/sale.ts'}),
      allOf(
        contains('<review number="1"'),
        contains('The first approval.'),
        contains('<review number="2"'),
        contains('lines 2 took the place of:\n- two'),
        endsWith('Nothing in src/sale.ts waits for the person.'),
      ),
    );
    expect(
      await app.use('read_history', {'path': 'src/new.ts'}),
      'The person never approved src/new.ts.',
    );
  });

  test('approve no version of a file that the person has not heard about', () async {
    await app.desk.approve([await app.desk.readFile('src/sale.ts')]);
    await app.projects.write('shop', 'src/sale.ts', 'one\nTWO\nthree\n');
    await app.desk.recheck();
    await app.use('read_change', {'path': 'src/sale.ts'});
    await app.projects.write('shop', 'src/sale.ts', 'one\nTWO\nTHREE\n');
    await app.desk.recheck();
    app.companionTalk.endTurn();
    await until(() => !app.container.read(companionProvider).isThinking);
    await app.ask('onaylıyorum');

    final refusal = await app.use('approve', {
      'paths': ['src/sale.ts'],
    });
    expect(refusal, contains('changed again'));
    expect(app.desk.standings['src/sale.ts'], Standing.changed);

    expect(await app.use('read_change', {'path': 'src/sale.ts'}), contains('- three'));
    await app.use('approve', {
      'paths': ['src/sale.ts'],
    });
    expect(app.desk.standings['src/sale.ts'], Standing.reviewed);
  });

  test('approve only when the person has spoken', () async {
    Standing? standing() => app.container.read(standingsProvider)['src/sale.ts'];
    const files = {
      'paths': ['src/sale.ts'],
    };
    app.companionTalk.endTurn();
    await until(() => !app.container.read(companionProvider).isThinking);
    app.companion.visit('src/sale.ts');
    await app.untilAsked(2);
    expect(await app.use('approve', files), 'only the person decides this, ask them first');
    expect(standing(), Standing.unreviewed);

    app.companionTalk.endTurn();
    await app.ask('tamam, onaylıyorum');
    expect(await app.use('approve', files), 'Written down. Changed files that still wait: 0.');
    expect(standing(), Standing.reviewed);
  });

  test('try code in a copy and tell how it ended', () async {
    TrialStage? stage() => app.container.read(trialProvider)?.stage;
    final answer = await app.use('try_code', {
      'title': 'Satış toplamı',
      'command': 'cat src/sale.ts extra.txt',
      'files': [
        {'path': 'extra.txt', 'text': 'four\n'},
      ],
    });
    expect(answer, 'It ended with 0.\none\ntwo\nthree\nfour\n');
    expect(stage(), TrialStage.passed);
    expect(app.container.read(filesProvider).map((file) => file.path), files.keys);

    await app.use('try_code', {'title': 'Kalan', 'command': 'exit 1'});
    expect(stage(), TrialStage.failed);

    final running = app.use('try_code', {'title': 'Uzun', 'command': 'sleep 61.5'});
    await until(() => stage() == TrialStage.running);
    app.companionTalk.endTurn();
    await app.ask('boş ver');
    expect(await running, startsWith('It was stopped before it ended.'));
    expect(stage(), isNull);
  }, testOn: 'mac-os');

  test('keep a note with new code, write it into the file, and take it away', () async {
    await app.use('open_file', {'path': 'src/sale.ts'});
    await app.use('write_note', {
      'text': 'İki yetmez.',
      'start_line': 2,
      'replacement': 'TWO\nTWO AND A HALF',
    });
    final note = app.container.read(notesProvider).single;
    expect(note.path, 'src/sale.ts');
    expect(note.newCode?.before, ['two']);
    expect(note.newCode?.after, ['TWO', 'TWO AND A HALF']);

    expect(
      await app.use('apply_note', {'note': note.id}),
      'the person has not seen this new code yet, ask before you write it',
    );
    app.companionTalk.endTurn();
    await app.ask('evet, yaz');
    await app.use('apply_note', {'note': note.id});
    expect((await app.desk.readFile('src/sale.ts')).text, 'one\nTWO\nTWO AND A HALF\nthree\n');
    expect(
      await app.use('apply_note', {'note': note.id}),
      'this note has no new code that is left to write',
    );
    await app.use('undo_note', {'note': note.id});
    expect((await app.desk.readFile('src/sale.ts')).text, files['src/sale.ts']);
    await app.use('remove_note', {'note': note.id});
    expect(app.container.read(notesProvider), isEmpty);
  });

  test('keep in mind what the person wants remembered, also on another day', () async {
    const rule = '“Mağaza” de, “dükkân” deme.';
    await app.use('remember', {'text': rule});
    await app.restart();
    await app.ask('devam');
    expect(app.companionTalk.asked.single, contains('Keep to it in every answer:\n$rule\n'));

    expect(
      await app.use('forget', {'text': 'Mağaza de.'}),
      'you remember no such thing, only:\n$rule',
    );
    await app.use('forget', {'text': rule});
    expect(app.container.read(memoriesProvider), isEmpty);
  });

  test('refuse a file outside the project', () async {
    expect(
      await app.use('open_file', {'path': '../../etc/hosts'}),
      'the project has no file ../../etc/hosts',
    );
    expect(app.openPath, isNull);
  });

  test('light the files of a folder on the map', () async {
    await app.use('show_map', {
      'paths': ['src'],
    });
    await until(() => app.container.read(roomProvider).pointedPaths.length == 2);
    expect(app.container.read(roomProvider).room, Room.map);
  });
}
