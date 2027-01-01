import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show TextField;
import 'package:obelus/language/language.dart';
import 'package:obelus/app/app-frame.dart';
import 'package:obelus/companion/sign-in.dart';
import 'package:obelus/setting/setting-page.dart';
import 'package:obelus/setting/setting-view.dart';
import 'package:obelus/setting/settings.dart';
import 'package:obelus/theme/looks.dart';
import 'package:obelus/voice/voice-choice.dart';
import 'package:obelus_core/obelus_core.dart';

import '../support/recording_desk.dart';
import '../support/setting_view_fixture.dart';

void main() {
  late RecordingDesk desk;

  setUp(() => desk = RecordingDesk());

  Future<void> show(
    WidgetTester tester, {
    String? section,
    SpeechModelState pack = const ModelReady(),
    Settings settings = const Settings(),
    AssistantView assistant = claudeView,
  }) async {
    tester.view
      ..physicalSize = const Size(760, 510)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      AppFrame(
        looks: Looks.own,
        settings: settings,
        language: Language.english,
        home: SettingPage(
          view: settingViewOf(settings, pack: pack, assistant: assistant),
          desk: desk,
        ),
      ),
    );
    if (section == null) return;
    await tester.tap(find.text(section));
    await tester.pump();
  }

  Future<void> choose(WidgetTester tester, String chosen, String other) async {
    await tester.tap(find.text(chosen));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text(other));
    await tester.pumpAndSettle();
    await tester.tap(find.text(other));
    await tester.pump();
  }

  testWidgets('changes one thing and leaves the others', (tester) async {
    await show(tester, settings: const Settings(models: {Assistant.claude: 'haiku'}));
    await choose(tester, 'English', 'Türkçe');
    expect(
      (desk.changed!.language, desk.changed!.models),
      (Language.turkish, const {Assistant.claude: 'haiku'}),
    );
    await choose(tester, 'Dark 2026', 'Dracula');
    expect(
      (desk.changed!.theme, desk.changed!.models),
      ('dracula', const {Assistant.claude: 'haiku'}),
    );
  });

  group('the theme', () {
    testWidgets('has a dark and a light one while it follows the system', (tester) async {
      await show(tester, settings: const Settings(theme: Settings.systemTheme));
      await choose(tester, 'Dark 2026', 'Nord');
      expect((desk.changed!.theme, desk.changed!.darkTheme), (Settings.systemTheme, 'nord'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Light 2026'));
      await tester.pumpAndSettle();
      expect(find.text('Dracula'), findsNothing);

      await tester.pumpWidget(const SizedBox());
      await show(tester, settings: const Settings(theme: 'nord'));
      expect(find.text('Light 2026'), findsNothing);
    });

    testWidgets('is tried on along the list, and taken back when nothing is chosen', (
      tester,
    ) async {
      await show(tester, settings: const Settings(theme: 'dark-modern'));
      await tester.tap(find.text('Dark Modern'));
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown, character: '\uf701');
      expect(desk.changed!.theme, 'dark-plus');
      await show(tester, settings: desk.changed!);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      expect(desk.changed!.theme, 'github-dark');
      await show(tester, settings: desk.changed!);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape, character: '\u001b');
      expect(desk.changed!.theme, 'dark-modern');

      await show(tester, settings: desk.changed!);
      await tester.tap(find.text('Dark Modern'));
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.keyD, character: 'd');
      await tester.sendKeyEvent(LogicalKeyboardKey.keyR, character: 'r');
      expect(desk.changed!.theme, 'dracula');
      await show(tester, settings: desk.changed!);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(desk.changed!.theme, 'dracula');
      expect(find.text('Dracula'), findsOneWidget);
    });
  });

  testWidgets('sets the font as other editors do', (tester) async {
    await show(tester, section: 'Editor');
    await choose(tester, 'Google Sans Code', 'JetBrains Mono');
    expect(desk.changed!.font, 'JetBrains Mono');
    await tester.enterText(find.byType(TextField).last, '1,8');
    expect(desk.changed!.lineHeight, 1.8);
    await tester.tap(find.bySemanticsLabel('Increase Line Height'));
    expect(desk.changed!.lineHeight, 1.9);
    await tester.tap(find.text('Enable ligatures'));
    expect(desk.changed!.hasLigatures, isTrue);
  });

  group('the assistant', () {
    testWidgets('can be changed, and keeps the model of each', (tester) async {
      await show(
        tester,
        section: 'AI',
        settings: const Settings(models: {Assistant.codex: 'terra'}),
      );
      expect(find.textContaining('their text goes to Anthropic'), findsOneWidget);
      expect(find.text('Default. Fast responses, best for talking.'), findsOneWidget);
      await choose(tester, 'Sonnet', 'Opus');
      expect(desk.changed!.models, const {Assistant.codex: 'terra', Assistant.claude: 'opus'});
      await choose(tester, 'Claude', 'Gemini');
      expect(desk.changed!.assistant, Assistant.gemini);
    });

    testWidgets('says who pays for the talk', (tester) async {
      await show(tester, section: 'AI');
      expect(find.text('Claude Team'), findsOneWidget);
      expect(find.textContaining('nothing is charged on top'), findsOneWidget);

      await tester.pumpWidget(const SizedBox());
      await show(
        tester,
        section: 'AI',
        assistant: const AssistantView(
          assistant: Assistant.codex,
          isInstalled: true,
          login: PaidLogin(),
        ),
      );
      expect(find.text('API key'), findsOneWidget);
      expect(find.textContaining('would be billed by use'), findsOneWidget);
      expect(find.textContaining('nothing is charged on top'), findsNothing);
    });

    testWidgets('changes its account in the browser, and the person can give it up', (
      tester,
    ) async {
      await show(tester, section: 'AI');
      expect(find.textContaining('Claude Code in the terminal switches to it too'), findsOneWidget);
      await tester.tap(find.text('Change account'));

      Future<void> showStage(SignInStage stage, Login login) => show(
        tester,
        assistant: AssistantView(
          assistant: Assistant.gemini,
          isInstalled: true,
          login: login,
          signIn: stage,
        ),
      );
      await showStage(SignInStage.waiting, const NoLogin());
      expect(find.textContaining('open in your browser'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await showStage(SignInStage.failed, const NoLogin());
      expect(find.text('The sign-in was not completed.'), findsOneWidget);
      await tester.tap(find.text('Sign in'));
      expect(desk.asked, ['signIn', 'cancelSignIn', 'signIn']);
    });

    testWidgets('says where to get a program that is missing', (tester) async {
      await show(
        tester,
        section: 'AI',
        assistant: const AssistantView(assistant: Assistant.gemini, isInstalled: false),
      );
      expect(find.textContaining('Install it from antigravity.google'), findsOneWidget);
      await tester.tap(find.text('Check again'));
      expect(desk.asked, ['lookAgain']);
    });
  });

  group('the font size', () {
    testWidgets('changes with the arrows and stops at the largest', (tester) async {
      await show(
        tester,
        section: 'Editor',
        settings: const Settings(fontSize: Settings.largestFontSize - 1),
      );
      final larger = find.bySemanticsLabel('Increase Font Size');
      await tester.tap(larger);
      expect(desk.changed!.fontSize, Settings.largestFontSize);
      await tester.tap(larger);
      expect(desk.changed!.fontSize, Settings.largestFontSize);
      await tester.tap(find.bySemanticsLabel('Decrease Font Size'));
      expect(desk.changed!.fontSize, Settings.largestFontSize - 1);
    });

    testWidgets('can be typed, and a size that does not exist is given up', (tester) async {
      await show(tester, section: 'Editor');
      await tester.enterText(find.byType(TextField).first, '1');
      expect(desk.changed, isNull);
      await tester.enterText(find.byType(TextField).first, '18');
      expect(desk.changed!.fontSize, 18);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      expect(desk.changed!.fontSize, 19);

      await tester.enterText(find.byType(TextField).first, '99');
      expect(desk.changed!.fontSize, 19);
      FocusManager.instance.primaryFocus!.unfocus();
      await tester.pump();
      expect(find.text('${Settings.defaultFontSize}'), findsOneWidget);
    });
  });

  testWidgets('lets a voice introduce itself when it is chosen and when asked again', (
    tester,
  ) async {
    await show(tester, section: 'Voice');
    await choose(tester, 'Female 4', 'Male 2');
    await tester.tap(find.bySemanticsLabel('Play'));
    expect(desk.introduced, [VoiceChoice.man2, VoiceChoice.woman4]);
    await tester.pumpAndSettle();
  });

  testWidgets('offers the speech models when they are missing', (tester) async {
    await show(tester, section: 'Voice', pack: const ModelAbsent());
    expect(find.text('System voice'), findsOneWidget);
    expect(find.text('700\u00a0MB'), findsOneWidget);
    await tester.tap(find.text('Download'));
    expect(desk.downloads, 1);
  });

  testWidgets('says that the download failed and tries again', (tester) async {
    await show(tester, section: 'Voice', pack: const ModelAbsent(hasFailed: true));
    expect(find.text('The speech models could not be downloaded.'), findsOneWidget);
    await tester.tap(find.text('Try again'));
    expect(desk.downloads, 1);
  });

  testWidgets('shows how far the download is and can give it up', (tester) async {
    await show(tester, section: 'Voice', pack: const ModelDownloading(180000000));
    expect(find.text('180\u00a0MB / 720\u00a0MB'), findsOneWidget);
    expect(
      tester.widget<FractionallySizedBox>(find.byType(FractionallySizedBox)).widthFactor,
      0.25,
    );
    await tester.tap(find.text('Cancel'));
    expect(desk.removals, 1);
  });

  testWidgets('removes the speech models only after asking', (tester) async {
    await show(tester, section: 'Voice');
    for (final (answer, removals) in [('Cancel', 0), ('Delete', 1)]) {
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(answer).last);
      await tester.pumpAndSettle();
      expect(desk.removals, removals);
    }
  });
}
