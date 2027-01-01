import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:obelus/app/app-frame.dart';
import 'package:obelus/companion/instruction.dart';
import 'package:obelus/language/generated/copy.dart';
import 'package:obelus/language/language.dart';
import 'package:obelus_core/obelus_core.dart' show Assistant;
import 'package:obelus/reading/reading-provider.dart';
import 'package:obelus/setting/settings.dart';
import 'package:obelus/stage/lit-code.dart';
import 'package:obelus/stage/stage.dart';
import 'package:obelus/stage/ask-line.dart';
import 'package:obelus/theme/looks.dart';
import 'package:obelus/voice/grammar.dart';
import 'package:obelus/voice/grammar-catalog.dart';
import 'package:obelus/voice/spoken-command.dart';
import 'package:obelus/walk/walk.dart';

import '../support/app_fixture.dart';
import '../support/settle.dart';

const _path = 'src/main.ts';

void main() {
  test('begins in English, whatever the computer speaks', () {
    expect(const Settings().language, Language.english);
    expect(Settings.fromJson(const {'language': 'xx'}).language, Language.english);
    expect(Settings.fromJson(const {'language': 'tr'}).language, Language.turkish);
  });

  test('has texts, commands and instructions for every language', () {
    expect(
      {for (final locale in Copy.supportedLocales) locale.languageCode},
      {for (final language in Language.values) language.code},
    );
    for (final language in Language.values) {
      final grammar = grammars[language]!;
      expect(grammar.locale, startsWith(language.code));
      for (final MapEntry(key: command, value: wordings) in grammar.commands.entries) {
        for (final wording in wordings) {
          expect(commandIn([wording], grammar), command, reason: '${language.name}: $wording');
        }
      }
      expect(grammar.commands.keys, VoiceCommand.values);
      expect(
        companionInstructions(language, Assistant.claude),
        contains('Speak ${language.englishName} as'),
      );
    }
  });

  for (final language in Language.values) {
    testWidgets('fits a narrow window in ${language.englishName}', (tester) async {
      tester.view
        ..physicalSize = const Size(900, 640)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      late AppFixture app;
      await tester.runAsync(() async {
        app = await AppFixture.start();
        await app.project('shop', {_path: 'open();\nclose();\n', 'README.md': '# Shop\n'});
        await app.projects.write('shop', _path, 'open(1);\nclose();\n');
        await app.desk.recheck();
      });
      addTearDown(() => tester.runAsync(app.end));
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: app.container,
          child: AppFrame(
            looks: Looks.own,
            settings: const Settings(theme: 'obelus-dark'),
            language: language,
            home: const Stage(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      app.reading.open(_path);
      app.container.read(roomProvider.notifier).enter(Room.code);
      await settleUntil(tester, () => app.container.read(shownContentProvider) != null);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      final microphone = tester.getCenter(find.byType(MicrophoneButton)).dx;
      expect(microphone > 450, language == Language.arabic);
      final code = tester.element(find.byType(LitCode));
      expect(Directionality.of(code), TextDirection.ltr);
    });
  }
}
