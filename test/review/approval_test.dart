import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:obelus/language/language.dart';
import 'package:obelus/app/app-frame.dart';
import 'package:obelus/app/command.dart';
import 'package:obelus/project/project-provider.dart';
import 'package:obelus/review/change-mark.dart';
import 'package:obelus/review/review-history.dart';
import 'package:obelus/review/review-provider.dart';
import 'package:obelus/setting/settings.dart';
import 'package:obelus/shared/icon.dart';
import 'package:obelus/stage/stage.dart';
import 'package:obelus/theme/looks.dart';
import 'package:obelus/voice/hearing.dart';
import 'package:obelus/walk/walk.dart';
import 'package:obelus_core/obelus_core.dart';

import '../support/app_fixture.dart';
import '../support/settle.dart';

const _path = 'src/sale.ts';

void main() {
  late AppFixture app;

  Standing? standing() => app.container.read(standingsProvider)[_path];

  Future<void> show(WidgetTester tester) async {
    tester.view
      ..physicalSize = const Size(1300, 700)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.runAsync(() async {
      app = await AppFixture.start();
      await app.project('shop', {_path: 'one\ntwo\nthree\nfour\n'});
      await app.desk.approve([await app.desk.readFile(_path)]);
      await app.projects.write('shop', _path, 'one\nTWO\nthree\n');
      await app.desk.recheck();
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
    app.reading.open(_path);
    app.container.read(roomProvider.notifier).enter(Room.code);
    await settleUntil(tester, () => find.byType(ChangeMark).evaluate().isNotEmpty);
    await tester.pumpAndSettle();
  }

  testWidgets('marks the lines that changed and lets the person approve the file', (tester) async {
    await show(tester);
    expect(find.byType(ChangeMark), findsNWidgets(2));
    expect(find.text('2 satır değişti'), findsOneWidget);

    await tester.tap(find.text('Onayla'));
    await settleUntil(tester, () => standing() == Standing.reviewed);
    await tester.pumpAndSettle();
    expect(find.byType(ChangeMark), findsNothing);
    expect(find.text('Onayla'), findsNothing);
    expect(app.conversations, isEmpty);

    await tester.tap(find.text('review edildi'));
    await settleUntil(tester, () => standing() == Standing.changed);
    await tester.pumpAndSettle();
    expect(find.text('Onayla'), findsOneWidget);
  });

  testWidgets('shows how the file was at each review, and what had changed until then', (
    tester,
  ) async {
    await show(tester);
    await tester.tap(find.text('Onayla'));
    await settleUntil(tester, () => standing() == Standing.reviewed);
    await tester.runAsync(() async {
      await app.projects.write('shop', _path, 'one\nTWO\nTHREE\n');
      await app.desk.recheck();
    });
    await settleUntil(tester, () => app.container.read(openChangesProvider)?.length == 1);
    await tester.pumpAndSettle();

    await tester.tap(
      find.byWidgetPredicate((widget) => widget is ObelusIcon && widget.glyph == Glyph.history),
    );
    await tester.pumpAndSettle();
    expect(find.text('Şimdiki hâli'), findsOneWidget);
    expect(find.text('1 satır değişti'), findsNWidgets(2));
    expect(find.text('ilk review'), findsOneWidget);
    await tester.tap(find.text('2 satır değişti'));
    await tester.pumpAndSettle();
    expect(app.container.read(lookBackProvider)!.content.text, 'one\nTWO\nthree\n');
    expect(find.byType(ChangeMark), findsNWidgets(2));
    expect(find.text('Onayla'), findsNothing);
    app.container.read(commandsProvider).approve();
    await tester.pumpAndSettle();
    expect(standing(), Standing.changed, reason: 'the past cannot be approved');

    await tester.tap(find.text('Şimdiki hâline dön'));
    await tester.pumpAndSettle();
    expect(find.byType(ChangeMark), findsOneWidget);
    expect(find.text('Onayla'), findsOneWidget);
  });

  testWidgets('comes back to now when the light falls on the file', (tester) async {
    await show(tester);
    final look = app.container.read(lookBackProvider.notifier);
    look.show(app.container.read(openReviewsProvider).single);
    await tester.pumpAndSettle();
    expect(find.byType(ChangeMark), findsNothing);
    app.container.read(companionLightProvider.notifier).shineOn(const LineRange(1, 1));
    await tester.pumpAndSettle();
    expect(app.container.read(lookBackProvider), isNull);
  });

  testWidgets('has Claude go on after an approval while the two of them talk', (tester) async {
    await show(tester);
    await tester.runAsync(() => app.container.read(hearingProvider.notifier).start('tr-TR'));
    app.container.read(commandsProvider).approve();
    await settleUntil(
      tester,
      () => app.conversations.isNotEmpty && app.companionTalk.asked.isNotEmpty,
    );
    expect(standing(), Standing.reviewed);
    expect(app.companionTalk.asked.single, contains('The person approved this file.'));
  });
}
