import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:obelus/language/language.dart';
import 'package:obelus/app/app-frame.dart';
import 'package:obelus/app/shortcut.dart';
import 'package:obelus/code/code-view.dart';
import 'package:obelus/navigation/crumb-line.dart';
import 'package:obelus/navigation/journey.dart';
import 'package:obelus/project/project-provider.dart';
import 'package:obelus/reading/reading-provider.dart';
import 'package:obelus/review/review-provider.dart';
import 'package:obelus/setting/settings.dart';
import 'package:obelus/shared/button.dart';
import 'package:obelus/shared/icon.dart';
import 'package:obelus/stage/stage.dart';
import 'package:obelus/theme/looks.dart';
import 'package:obelus/walk/walk.dart';
import 'package:obelus_core/obelus_core.dart';

import '../support/app_fixture.dart';
import '../support/settle.dart';

const _rate = 'libs/common/src/money/rate.ts';
const _main = 'apps/shop/src/main.ts';

final _files = {
  _rate: [for (var line = 1; line <= 300; line++) 'rate($line);'].join('\n'),
  'libs/common/src/money/round.ts': 'round();\n',
  'libs/common/src/guard/role.ts': 'role();\n',
  'libs/common/src/index.ts': 'export {};\n',
  _main: 'open();\n',
  'apps/shop/src/sale/sale.ts': 'sale();\n',
};

void main() {
  late AppFixture app;

  RoomState room() => app.container.read(roomProvider);

  JourneyState journey() => app.container.read(journeyProvider);

  Finder arrow(Glyph glyph) =>
      find.byWidgetPredicate((widget) => widget is IconAction && widget.glyph == glyph);

  Finder crumb(String name) =>
      find.descendant(of: find.byType(CrumbLine), matching: find.text(name));

  Future<void> show(WidgetTester tester, {double width = 1300}) async {
    tester.view
      ..physicalSize = Size(width, 800)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.runAsync(() async {
      app = await AppFixture.start();
      app.voice.isInstant = true;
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
          home: const AppShortcuts(child: Stage()),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> read(WidgetTester tester, String path) async {
    app.reading.open(path);
    app.container.read(roomProvider.notifier).enter(Room.code);
    await settleUntil(tester, () => app.container.read(shownContentProvider)?.path == path);
    await tester.pumpAndSettle();
  }

  testWidgets('goes back from a file to the folder it was opened from, and forward again', (
    tester,
  ) async {
    await show(tester);
    expect(journey(), (canGoBack: false, canGoForward: false));
    app.container.read(roomProvider.notifier).openFolder('libs/common');
    await tester.pumpAndSettle();
    await read(tester, _rate);

    await tester.tap(arrow(Glyph.arrowLeft));
    await tester.pumpAndSettle();
    expect((room().room, room().folder), (Room.map, 'libs/common'));
    await tester.tap(arrow(Glyph.arrowLeft));
    await tester.pumpAndSettle();
    expect((room().room, room().folder), (Room.map, null));
    expect(journey(), (canGoBack: false, canGoForward: true));

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    expect((room().room, app.openPath), (Room.code, _rate));
    expect(journey(), (canGoBack: true, canGoForward: false));
    expect(app.conversations, isEmpty);
  });

  testWidgets('finds a file again where the person left it', (tester) async {
    await show(tester);
    await read(tester, _rate);
    app.container.read(companionLightProvider.notifier).shineOn(const LineRange.single(200));
    await tester.pumpAndSettle();
    int top() => app.container.read(codeViewProvider).lines!.startLine;
    final left = top();
    expect(left, greaterThan(150));
    await read(tester, _main);
    expect(top(), 1);

    await tester.tap(arrow(Glyph.arrowLeft));
    await settleUntil(tester, () => app.container.read(shownContentProvider)?.path == _rate);
    await tester.pumpAndSettle();
    expect(top(), closeTo(left, 1));
  });

  testWidgets('goes back to the files that were picked by their standing', (tester) async {
    await show(tester);
    app.container.read(shownStandingProvider.notifier).toggle(Standing.unreviewed);
    await read(tester, _main);
    app.container.read(shownStandingProvider.notifier).show(null);
    await tester.tap(arrow(Glyph.arrowLeft));
    await tester.pumpAndSettle();
    expect(room().room, Room.map);
    expect(app.container.read(shownStandingProvider), Standing.unreviewed);
  });

  testWidgets('starts afresh with another project', (tester) async {
    await show(tester);
    await read(tester, _main);
    expect(journey().canGoBack, isTrue);
    await tester.runAsync(() => app.project('till', {'src/a.ts': '1'}));
    await tester.pumpAndSettle();
    expect(journey(), (canGoBack: false, canGoForward: false));
  });

  testWidgets('leads by the path to every folder above the file', (tester) async {
    await show(tester);
    await read(tester, _rate);
    for (final name in ['Harita', 'libs/common', 'src/money', 'rate.ts']) {
      expect(crumb(name), findsOneWidget);
    }
    await tester.tap(crumb('src/money'));
    await tester.pumpAndSettle();
    expect(room().folder, 'libs/common/src/money');
    expect(crumb('rate.ts'), findsNothing);
    await tester.tap(crumb('Harita'));
    await tester.pumpAndSettle();
    expect((room().room, room().folder), (Room.map, null));
    expect(app.conversations, isEmpty);
  });

  testWidgets('keeps the name of the file when the window is narrow', (tester) async {
    await show(tester, width: 760);
    await read(tester, _rate);
    expect(crumb('rate.ts'), findsOneWidget);
    expect(crumb('…'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('goes from change to change, and after the approval to the next file', (
    tester,
  ) async {
    await show(tester);
    await tester.runAsync(() async {
      final lines = _files[_rate]!.split('\n');
      await app.desk.approve([
        for (final path in [_rate, _main]) await app.desk.readFile(path),
      ]);
      lines[99] = 'changed();';
      lines[249] = 'changed();';
      await app.projects.write('shop', _rate, lines.join('\n'));
      await app.projects.write('shop', _main, 'open(1);\n');
      await app.desk.recheck();
    });
    await read(tester, _rate);
    bool sees(int line) => app.container.read(codeViewProvider).lines!.contains(line);
    await settleUntil(tester, () => app.container.read(openChangesProvider) != null);
    await tester.pumpAndSettle();
    expect(sees(100), isTrue);
    await tester.tap(arrow(Glyph.arrowDown));
    await tester.pumpAndSettle();
    expect(sees(250), isTrue);
    await tester.tap(arrow(Glyph.arrowUp));
    await tester.pumpAndSettle();
    expect(sees(100), isTrue);

    await tester.tap(find.text('Onayla'));
    await settleUntil(
      tester,
      () => app.container.read(standingsProvider)[_rate] == Standing.reviewed,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sonraki dosya'));
    await settleUntil(tester, () => app.openPath == _main);
    await tester.pumpAndSettle();
  });
}
