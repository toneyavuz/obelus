import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:obelus/language/language.dart';
import 'package:obelus/app/app-frame.dart';
import 'package:obelus/note/note-page.dart';
import 'package:obelus/project/project-provider.dart';
import 'package:obelus/setting/settings.dart';
import 'package:obelus/theme/looks.dart';

import '../support/app_fixture.dart';
import '../support/settle.dart';

void main() {
  testWidgets('shows what Claude remembers, and has it forget what is not wanted', (tester) async {
    late AppFixture app;
    await tester.runAsync(() async {
      app = await AppFixture.start();
      await app.project('shop', {'src/main.ts': 'open();\n'});
      await app.desk.remember('“Mağaza” de.');
      await app.desk.remember('Kampanya ekranı henüz yok.');
    });
    addTearDown(() => tester.runAsync(app.end));
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: app.container,
        child: AppFrame(
          looks: Looks.own,
          settings: const Settings(theme: 'obelus-dark'),
          language: Language.turkish,
          home: const NotePage(),
        ),
      ),
    );
    expect(find.text('“Mağaza” de.'), findsOneWidget);
    expect(find.text('Kampanya ekranı henüz yok.'), findsOneWidget);

    await tester.tap(find.text('Sil').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sil').last);
    await settleUntil(tester, () => app.container.read(memoriesProvider).length == 1);
    await tester.pumpAndSettle();
    expect(find.text('“Mağaza” de.'), findsNothing);
    expect(find.text('Kampanya ekranı henüz yok.'), findsOneWidget);
  });
}
