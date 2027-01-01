import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:obelus/app/app-frame.dart';
import 'package:obelus/app/shortcut.dart';
import 'package:obelus/companion/companion.dart';
import 'package:obelus/language/language.dart';
import 'package:obelus/setting/settings.dart';
import 'package:obelus/shared/button.dart';
import 'package:obelus/shared/icon.dart';
import 'package:obelus/stage/stage.dart';
import 'package:obelus/theme/looks.dart';
import 'package:obelus/walk/performer.dart';

import '../support/app_fixture.dart';
import '../support/settle.dart';

const _path = 'src/main.ts';

void main() {
  late AppFixture app;

  Performance performance() => app.container.read(performerProvider);

  Future<void> show(WidgetTester tester) async {
    tester.view
      ..physicalSize = const Size(1300, 800)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.runAsync(() async {
      app = await AppFixture.start();
      await app.project('shop', {_path: 'open();\nclose();\n'});
      await app.ask('anlat');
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
    await tester.runAsync(() async {
      await app.use('open_file', {'path': _path});
      await app.use('show', {'start_line': 1, 'end_line': 1, 'say': 'Burada açılıyor.'});
      await app.use('show', {'start_line': 2, 'end_line': 2, 'say': 'Burada kapanıyor.'});
    });
    app.companionTalk
      ..say('Kalsın mı?')
      ..endTurn();
    await settleUntil(tester, () => performance().telling.sentences.length == 3);
    await settleUntil(tester, () => app.voice.spoken.length == 1);
    await tester.pump(const Duration(milliseconds: 300));
  }

  Future<void> hear(WidgetTester tester, String sentence) async {
    await settleUntil(tester, () => app.voice.spoken.last == sentence);
    await tester.pump(const Duration(milliseconds: 300));
  }

  testWidgets('tells the step, the time that is left and what each step is about', (tester) async {
    await show(tester);
    for (final text in ['Adım 1 / 3', '0:06 kaldı', 'Satır 1', 'Satır 2', 'Soru']) {
      expect(find.text(text), findsOneWidget);
    }
    app.voice.finish();
    await hear(tester, 'Burada kapanıyor.');
    expect(find.text('Adım 2 / 3'), findsOneWidget);
    expect(find.text('0:04 kaldı'), findsOneWidget);
    app.voice.position = const Duration(milliseconds: 1200);
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('0:03 kaldı'), findsOneWidget);
  });

  testWidgets('says a sentence again when the person clicks on it', (tester) async {
    await show(tester);
    app.voice.finish();
    await hear(tester, 'Burada kapanıyor.');
    await tester.tap(find.bySemanticsLabel('Burada açılıyor.'));
    await hear(tester, 'Burada açılıyor.');
    expect(app.voice.spoken, hasLength(3));
    expect(find.text('Adım 1 / 3'), findsOneWidget);
  });

  testWidgets('goes back, rests and goes on by the keys J, K and L', (tester) async {
    await show(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyL);
    await hear(tester, 'Burada kapanıyor.');
    await tester.sendKeyEvent(LogicalKeyboardKey.keyJ);
    await hear(tester, 'Burada açılıyor.');
    await tester.sendKeyEvent(LogicalKeyboardKey.keyK);
    await settleUntil(tester, () => !performance().isRunning);
    expect(app.voice.spoken, hasLength(3));
    await tester.sendKeyEvent(LogicalKeyboardKey.keyK);
    await settleUntil(tester, () => app.voice.spoken.length == 4);
    expect(app.voice.spoken.last, 'Burada açılıyor.');
  });

  testWidgets('says earlier words again from the page of the talk', (tester) async {
    await show(tester);
    app.voice.isInstant = true;
    app.voice.finish();
    await settleUntil(tester, () => performance().telling.isOver && !performance().isRunning);
    await tester.tap(find.text('Konuşma'));
    await tester.pumpAndSettle();
    final said = app.container.read(companionProvider).lines.length;
    await tester.tap(
      find.byWidgetPredicate((widget) => widget is IconAction && widget.glyph == Glyph.play).last,
    );
    await settleUntil(tester, () => app.voice.spoken.length == 4);
    await tester.pumpAndSettle();
    expect(app.voice.spoken.last, 'Burada açılıyor.');
    expect(performance().telling.isEarlier, isTrue);
    expect(app.container.read(companionProvider).lines, hasLength(said));
  });
}
