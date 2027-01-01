import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:obelus/language/language.dart';
import 'package:obelus/app/app-frame.dart';
import 'package:obelus/app/status-menu.dart';
import 'package:obelus/companion/assistant-provider.dart';
import 'package:obelus/project/project-provider.dart';
import 'package:obelus/setting/setting-desk.dart';
import 'package:obelus/setting/setting-window.dart';
import 'package:obelus/setting/settings.dart';
import 'package:obelus/theme/looks.dart';
import 'package:obelus/voice/hearing.dart';
import 'package:obelus_core/obelus_core.dart' show Assistant;

import '../support/app_fixture.dart';
import '../support/recording_desk.dart';
import '../support/setting_view_fixture.dart';

void main() {
  const status = MethodChannel('obelus/status');

  testWidgets('offers what fits the moment and opens the settings', (tester) async {
    final messenger = tester.binding.defaultBinaryMessenger;
    final menus = <List<List<String>>>[];
    final labels = <String>[];
    final settingCalls = <String>[];
    messenger
      ..setMockMethodCallHandler(status, (call) async {
        menus.add([
          for (final group in call.arguments as List<Object?>)
            [for (final entry in group! as List<Object?>) (entry! as Map)['id'] as String],
        ]);
        final talk = ((call.arguments as List<Object?>).first! as List<Object?>).last! as Map;
        labels.add(talk['label'] as String);
        return null;
      })
      ..setMockMethodCallHandler(settingChannel, (call) async {
        settingCalls.add(call.method);
        return null;
      });
    addTearDown(() {
      messenger
        ..setMockMethodCallHandler(status, null)
        ..setMockMethodCallHandler(settingChannel, null);
    });
    final hearing = FakeHearing();
    final container = ProviderContainer(
      overrides: [
        hearingProvider.overrideWith(() => hearing),
        assistantProvider.overrideWithValue(Assistant.codex),
        currentProjectProvider.overrideWithBuild((_, _) => 'shop'),
        settingDeskProvider.overrideWithValue(RecordingDesk()),
        settingViewProvider.overrideWithValue(settingViewOf(const Settings())),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: AppFrame(
          looks: Looks.own,
          settings: const Settings(theme: 'obelus-light'),
          language: Language.english,
          home: const StatusMenu(child: SizedBox()),
        ),
      ),
    );
    await tester.pump();
    expect(menus.last, [
      ['show', 'talk'],
      ['settings'],
      ['quit'],
    ]);

    expect(labels.last, 'Talk with Codex');

    await hearing.start('en-US');
    await tester.pump();
    expect(menus.last.first, ['show', 'silence']);

    await messenger.handlePlatformMessage(
      status.name,
      status.codec.encodeMethodCall(const MethodCall('choose', 'settings')),
      (_) {},
    );
    expect(settingCalls, ['open']);
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
}
