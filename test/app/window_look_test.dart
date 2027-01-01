import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:obelus/language/language.dart';
import 'package:obelus/app/app-frame.dart';
import 'package:obelus/app/window-look.dart';
import 'package:obelus/setting/setting-desk.dart';
import 'package:obelus/setting/setting-window.dart';
import 'package:obelus/setting/settings.dart';
import 'package:obelus/shared/platform.dart';
import 'package:obelus/theme/looks.dart';

import '../support/recording_desk.dart';
import '../support/setting_view_fixture.dart';

void main() {
  testWidgets('dresses the windows in the chosen look', (tester) async {
    final messenger = tester.binding.defaultBinaryMessenger;
    const windows = MethodChannel('window_manager');
    final brightness = <Object?>[];
    final titles = <Object?>[];
    messenger
      ..setMockMethodCallHandler(windows, (call) async {
        brightness.add((call.arguments as Map)['brightness']);
        return null;
      })
      ..setMockMethodCallHandler(settingChannel, (call) async {
        titles.add((call.arguments as Map)['title']);
        return null;
      });
    addTearDown(() {
      messenger
        ..setMockMethodCallHandler(windows, null)
        ..setMockMethodCallHandler(settingChannel, null);
    });
    Widget app(String theme, Language language) => ProviderScope(
      overrides: [
        settingDeskProvider.overrideWithValue(RecordingDesk()),
        settingViewProvider.overrideWithValue(settingViewOf(const Settings())),
      ],
      child: AppFrame(
        looks: Looks.own,
        settings: Settings(theme: theme),
        language: language,
        home: const WindowLook(child: SizedBox()),
      ),
    );

    await tester.pumpWidget(app('obelus-dark', Language.english));
    await tester.pumpWidget(app('obelus-light', Language.english));
    await tester.pump();
    expect(brightness, ['dark', 'light']);
    await tester.pumpWidget(app('obelus-light', Language.turkish));
    await tester.pumpAndSettle();
    expect(brightness.last, 'light');
    expect(titles.lastOrNull, isMac ? 'Ayarlar' : null);
  }, variant: const TargetPlatformVariant({TargetPlatform.macOS, TargetPlatform.linux}));
}
