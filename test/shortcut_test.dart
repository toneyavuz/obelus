import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show MaterialApp, Scaffold, TextField;
import 'package:obelus/language/language.dart';
import 'package:obelus/app/app-frame.dart';
import 'package:obelus/app/shortcut.dart';
import 'package:obelus/setting/setting-desk.dart';
import 'package:obelus/setting/setting-page.dart';
import 'package:obelus/setting/setting-store.dart';
import 'package:obelus/theme/looks.dart';
import 'package:obelus/voice/hearing.dart';
import 'package:obelus_core/obelus_core.dart';
import 'package:path/path.dart' as p;

import 'support/app_fixture.dart';
import 'support/recording_desk.dart';
import 'support/setting_view_fixture.dart';

void main() {
  testWidgets('works wherever the focus is, but leaves letters to a text field', (tester) async {
    final folder = Directory.systemTemp.createTempSync('shortcut-');
    final hearing = FakeHearing();
    final container = ProviderContainer(
      overrides: [
        settingsProvider.overrideWith(
          () => SettingStore(JsonFile(p.join(folder.path, 'settings.json')), const Settings()),
        ),
        hearingProvider.overrideWith(() => hearing),
      ],
    );
    final typed = TextEditingController();
    final field = FocusNode();
    addTearDown(() {
      typed.dispose();
      field.dispose();
      container.dispose();
      folder.deleteSync(recursive: true);
    });
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          home: AppShortcuts(
            child: Scaffold(
              body: TextField(controller: typed, focusNode: field),
            ),
          ),
        ),
      ),
    );

    int fontSize() => container.read(settingsProvider).fontSize;
    Future<void> pressLarger() async {
      await tester.sendKeyDownEvent(LogicalKeyboardKey.control);
      await tester.sendKeyEvent(LogicalKeyboardKey.equal);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.control);
    }

    await pressLarger();
    expect(fontSize(), Settings.defaultFontSize + 1);

    field.requestFocus();
    await tester.pump();
    await pressLarger();
    expect(fontSize(), Settings.defaultFontSize + 2);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyM);
    expect(hearing.told, isEmpty);

    field.unfocus();
    await tester.pump();
    await pressLarger();
    expect(fontSize(), Settings.defaultFontSize + 3);
  }, variant: TargetPlatformVariant.only(TargetPlatform.linux));

  testWidgets('opens and closes the settings inside the window', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          settingDeskProvider.overrideWithValue(RecordingDesk()),
          settingViewProvider.overrideWithValue(settingViewOf(const Settings())),
        ],
        child: AppFrame(
          looks: Looks.own,
          settings: const Settings(theme: 'obelus-light'),
          language: Language.english,
          home: const AppShortcuts(child: SizedBox()),
        ),
      ),
    );
    await tester.sendKeyDownEvent(LogicalKeyboardKey.control);
    await tester.sendKeyEvent(LogicalKeyboardKey.comma);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.control);
    await tester.pumpAndSettle();
    expect(find.byType(SettingPage), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.byType(SettingPage), findsNothing);
  }, variant: TargetPlatformVariant.only(TargetPlatform.linux));
}
