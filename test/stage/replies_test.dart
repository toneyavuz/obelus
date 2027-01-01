import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:obelus/app/app-frame.dart';
import 'package:obelus/app/command.dart';
import 'package:obelus/companion/companion.dart';
import 'package:obelus/language/language.dart';
import 'package:obelus/setting/settings.dart';
import 'package:obelus/stage/stage.dart';
import 'package:obelus/theme/looks.dart';
import 'package:obelus/walk/walk.dart';
import 'package:obelus_core/obelus_core.dart';

import '../support/app_fixture.dart';
import '../support/settle.dart';

const _path = 'src/main.ts';

void main() {
  late AppFixture app;

  Future<void> hearAnswer(WidgetTester tester) async {
    tester.view
      ..physicalSize = const Size(1300, 800)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.runAsync(() async {
      app = await AppFixture.start();
      app.voice.isInstant = true;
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
          home: const Stage(),
        ),
      ),
    );
    expect(find.text('Anlamadım'), findsNothing);
    await tester.runAsync(() async {
      await app.use('open_file', {'path': _path});
      await app.use('show', {'start_line': 1, 'end_line': 1, 'say': 'Burada açılıyor.'});
      await app.use('show', {'start_line': 2, 'end_line': 2, 'say': 'Burada kapanıyor.'});
    });
    app.companionTalk.endTurn();
    await settleUntil(tester, () => app.performed.length == 2);
    await tester.pumpAndSettle();
  }

  for (final (label, event) in [
    ('Anlamadım', 'The person did not understand'),
    ('Örnekle anlat', 'told as an example'),
  ]) {
    testWidgets('lets the person answer "$label" with one click', (tester) async {
      await hearAnswer(tester);
      await tester.tap(find.text(label));
      await settleUntil(tester, () => app.companionTalk.asked.length == 2);
      expect(app.companionTalk.asked.last, contains(event));
      expect(app.container.read(companionProvider).lines.last.text, label);
      app.companionTalk.endTurn();
      await settleUntil(tester, () => !app.container.read(companionProvider).isThinking);
    });
  }

  testWidgets('says everything again, with the light, without asking Claude', (tester) async {
    await hearAnswer(tester);
    final said = app.container.read(companionProvider).lines.length;
    final lights = <LineRange?>[];
    app.container.listen(companionLightProvider, (_, light) => lights.add(light));
    await tester.tap(find.text('Tekrar söyle'));
    await settleUntil(tester, () => app.voice.spoken.length == 4);
    await tester.pumpAndSettle();
    expect(app.voice.spoken, [
      'Burada açılıyor.',
      'Burada kapanıyor.',
      'Burada açılıyor.',
      'Burada kapanıyor.',
    ]);
    expect(lights, containsAllInOrder([const LineRange.single(1), const LineRange.single(2)]));
    expect(app.companionTalk.asked, hasLength(1));
    expect(app.container.read(companionProvider).lines, hasLength(said));
  });

  testWidgets('leaves the finished answer behind on the way to another page', (tester) async {
    await hearAnswer(tester);
    expect(find.text('anlat'), findsOneWidget);
    for (final page in ['Harita', 'Notlar']) {
      await tester.tap(find.text(page).last);
      await tester.pumpAndSettle();
      expect(find.text('Anlamadım'), findsNothing);
      expect(find.text('anlat'), findsNothing);
    }
    await tester.tap(find.text('Kod'));
    await tester.pumpAndSettle();
    expect(find.text('Anlamadım'), findsOneWidget);
  });

  testWidgets('keeps the answer about the map on the map', (tester) async {
    await hearAnswer(tester);
    await tester.runAsync(() => app.ask('nerede'));
    await tester.runAsync(
      () => app.use('show_map', {
        'paths': [_path],
      }),
    );
    app.companionTalk
      ..say('Burada duruyor.')
      ..endTurn();
    await settleUntil(tester, () => app.performed.length == 3);
    await tester.pumpAndSettle();
    expect(app.container.read(roomProvider).room, Room.map);
    expect(find.text('Anlamadım'), findsOneWidget);
    app.container.read(commandsProvider).openMapAt(const ['src']);
    await tester.pumpAndSettle();
    expect(find.text('Anlamadım'), findsNothing);
  });

  testWidgets('stops talking when the person goes to the map', (tester) async {
    await hearAnswer(tester);
    app.voice.isInstant = false;
    await tester.runAsync(() => app.ask('devam'));
    await tester.runAsync(
      () => app.use('show', {'start_line': 1, 'end_line': 1, 'say': 'Birinci satır.'}),
    );
    await tester.runAsync(
      () => app.use('show', {'start_line': 2, 'end_line': 2, 'say': 'İkinci satır.'}),
    );
    await settleUntil(tester, () => app.voice.spoken.last == 'Birinci satır.');
    await tester.tap(find.text('Harita').last);
    app.companionTalk.endTurn();
    await settleUntil(tester, () => !app.container.read(companionProvider).isThinking);
    await tester.pumpAndSettle();
    expect(app.container.read(roomProvider).room, Room.map);
    expect(app.voice.spoken, isNot(contains('İkinci satır.')));
    expect(find.text('Anlamadım'), findsNothing);
  });
}
