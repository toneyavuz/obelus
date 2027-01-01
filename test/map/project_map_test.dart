import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:obelus/language/language.dart';
import 'package:obelus/app/app-frame.dart';
import 'package:obelus/companion/companion.dart';
import 'package:obelus/map/map-view-kind.dart';
import 'package:obelus/map/mark-view.dart';
import 'package:obelus/map/project-map.dart';
import 'package:obelus/setting/setting-store.dart';
import 'package:obelus/shared/select.dart';
import 'package:obelus/theme/looks.dart';
import 'package:obelus/walk/walk.dart';
import 'package:obelus_core/obelus_core.dart';

import '../../packages/obelus_core/test/support/project_fixture.dart';
import '../support/app_fixture.dart';

const _files = {
  'libs/common/src/index.ts': 'export {};\n',
  'libs/common/src/money/round.ts': 'round();\n',
  'libs/common/src/money/rate.ts': 'rate();\nrate();\n',
  'libs/common/src/guard/role.ts': 'role();\n',
  'apps/shop/src/main.ts': 'open();\n',
  'README.md': '# Shop\n',
};

const _sale = Story(
  title: 'Bir satış',
  example: 'Ayşe',
  stops: [
    Stop(path: 'apps/shop/src/main.ts', title: 'Başlar'),
    Stop(path: 'libs/common/src/money/round.ts', title: 'Yuvarlanır'),
  ],
);

void main() {
  late AppFixture app;

  RoomState room() => app.container.read(roomProvider);

  Future<void> settle(WidgetTester tester, bool Function() condition) async {
    await tester.runAsync(() => until(condition));
    await tester.pumpAndSettle();
  }

  Future<void> show(WidgetTester tester) async {
    tester.view
      ..physicalSize = const Size(1300, 700)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.runAsync(() async {
      app = await AppFixture.start();
      await app.project('shop', _files);
    });
    addTearDown(() => tester.runAsync(app.end));
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: app.container,
        child: AppFrame(
          looks: Looks.own,
          settings: const Settings(theme: 'obelus-dark'),
          language: Language.turkish,
          home: const ProjectMap(),
        ),
      ),
    );
  }

  testWidgets('opens the folder of a heading and lets Claude talk about it', (tester) async {
    await show(tester);
    await tester.tap(find.text('libs/common'));
    await settle(tester, () => app.conversations.isNotEmpty && app.companionTalk.asked.isNotEmpty);

    expect(room().folder, 'libs/common');
    expect(find.text('money'), findsOneWidget);
    expect(find.text('index.ts'), findsOneWidget);
    expect(find.text('apps/shop'), findsNothing);
    expect(app.companionTalk.asked.single, contains('The person opened this folder on the map.'));
    expect(
      app.companionTalk.asked.single,
      contains('libs/common/src/money: 2 files, 0 changed, 0 reviewed'),
    );
    expect(
      [for (final line in app.container.read(companionProvider).lines) line.text],
      ['libs/common'],
    );
  });

  testWidgets('takes the second click of a double click for nothing more', (tester) async {
    await show(tester);
    final place = tester.getCenter(find.text('libs/common'));
    await tester.tapAt(place);
    await tester.pump(const Duration(milliseconds: 120));
    await tester.tapAt(place);
    await tester.pumpAndSettle();
    expect(room().room, Room.map);
    expect(room().trail, ['libs/common']);
    expect(app.openPath, isNull);
  });

  testWidgets('goes to a file by its name and finds the folder open again', (tester) async {
    await show(tester);
    await tester.tap(find.text('libs/common'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('money'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('rate.ts'));
    await settle(tester, () => room().room == Room.code);
    expect(app.openPath, 'libs/common/src/money/rate.ts');

    app.container.read(roomProvider.notifier).enter(Room.map);
    await tester.pumpAndSettle();
    expect(find.text('rate.ts'), findsOneWidget);
  });

  testWidgets('opens the root into its files', (tester) async {
    await show(tester);
    await tester.tap(find.text('Kök dizin'));
    await tester.pumpAndSettle();
    expect(find.text('README.md'), findsOneWidget);
    expect(find.text('libs/common'), findsNothing);
  });

  testWidgets('says inside a folder what each part holds, without a pointer over it', (
    tester,
  ) async {
    await show(tester);
    await tester.tap(find.text('libs/common'));
    await tester.pumpAndSettle();
    expect(find.text('4 dosya'), findsOneWidget);
    expect(find.text('rate.ts, round.ts'), findsOneWidget);

    await tester.runAsync(
      () => app.desk.caption({
        'libs/common': 'Ortak para ve yetki kuralları',
        'libs/common/src/money': 'Yuvarlama ve kur',
      }),
    );
    await tester.pumpAndSettle();
    expect(find.text('Ortak para ve yetki kuralları'), findsOneWidget);
    expect(find.text('Yuvarlama ve kur'), findsOneWidget);
    expect(find.text('rate.ts, round.ts'), findsNothing);
  });

  testWidgets('keeps every row in its place when a line arrives', (tester) async {
    await show(tester);
    await tester.tap(find.text('libs/common'));
    await tester.pumpAndSettle();
    final place = tester.getTopLeft(find.text('guard'));
    final file = tester.getTopLeft(find.text('index.ts'));
    await tester.runAsync(
      () => app.desk.caption({
        'libs/common/src/money': 'Yuvarlama ve kur',
        'libs/common/src/index.ts': 'Dışarı açılan adlar',
      }),
    );
    await tester.pumpAndSettle();
    expect(find.text('Yuvarlama ve kur'), findsOneWidget);
    expect(tester.getTopLeft(find.text('guard')), place);
    expect(tester.getTopLeft(find.text('index.ts')), file);
  });

  testWidgets('counts what changed, was approved and never seen, and shows only those', (
    tester,
  ) async {
    await show(tester);
    String? countOf(String name) {
      final row = find.ancestor(of: find.text(name), matching: find.byType(Row)).first;
      return tester
          .widgetList<Text>(find.descendant(of: row, matching: find.byType(Text)))
          .first
          .data;
    }

    await tester.runAsync(() async {
      final desk = app.desk;
      await desk.approve([
        for (final path in ['README.md', 'libs/common/src/money/rate.ts'])
          await desk.readFile(path),
      ]);
      await desk.visit('apps/shop/src/main.ts', 'only talked about');
      await app.projects.write('shop', 'libs/common/src/money/rate.ts', 'rate(2);\n');
      await desk.recheck();
    });
    await tester.pumpAndSettle();
    expect(countOf('değişti'), '1');
    expect(countOf('review edildi'), '1');
    expect(countOf('review edilmedi'), '4');

    await tester.tap(find.text('değişti'));
    await tester.pumpAndSettle();
    expect(find.text('rate.ts'), findsOneWidget);
    expect(find.text('common/src/money'), findsOneWidget);
    expect(find.text('main.ts'), findsNothing);
    await tester.tap(find.text('değişti'));
    await tester.pumpAndSettle();
    expect(find.text('apps/shop'), findsOneWidget);
  });

  testWidgets('names the file Claude points at', (tester) async {
    await show(tester);
    await tester.tap(find.text('libs/common'));
    await tester.pumpAndSettle();

    app.container.read(roomProvider.notifier).pointAt({'libs/common/src/money/rate.ts'});
    await tester.pumpAndSettle();
    await tester.tap(find.text('rate.ts'));
    await settle(tester, () => room().room == Room.code);
    expect(app.openPath, 'libs/common/src/money/rate.ts');
  });

  testWidgets('takes the title of a story to where the walk stands', (tester) async {
    await show(tester);
    await tester.runAsync(() => app.desk.putStory(_sale));
    app.container.read(walkProvider.notifier).begin(const Walk(_sale, index: 1));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bir satış'));
    await settle(tester, () => room().room == Room.code);
    expect(app.openPath, 'libs/common/src/money/round.ts');
    expect(app.container.read(walkProvider)!.index, 1);
  });

  testWidgets('shows the map the way the person chose, and keeps to it', (tester) async {
    await show(tester);
    expect(find.text('Otomatik'), findsOneWidget);
    expect(find.byType(MarkView), findsNothing);

    for (final (name, legend) in [
      ('Kareler', 'Her kare bir dosya.'),
      ('Dalga', 'Her çubuk bir dosya, boyu satır sayısı.'),
    ]) {
      await tester.tap(find.byType(Select<MapViewKind>));
      await tester.pumpAndSettle();
      await tester.runAsync(() => tester.tap(find.text(name)));
      await tester.pumpAndSettle();
      expect(find.byType(MarkView), findsOneWidget);
      expect(find.text(legend), findsOneWidget);
    }
    expect(app.container.read(settingsProvider).toJson()['mapView'], 'wave');
    await tester.tap(find.text('libs/common'));
    await tester.pumpAndSettle();
    expect(room().folder, 'libs/common');
    expect(find.byType(MarkView), findsOneWidget);
  });
}
