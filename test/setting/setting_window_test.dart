import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:obelus/setting/setting-desk.dart';
import 'package:obelus/setting/setting-view.dart';
import 'package:obelus/setting/setting-window-app.dart';
import 'package:obelus/setting/setting-window.dart';
import 'package:obelus/setting/settings.dart';
import 'package:obelus/theme/look.dart';
import 'package:obelus/theme/looks.dart';
import 'package:obelus/voice/voice-choice.dart';

import '../support/recording_desk.dart';
import '../support/setting_view_fixture.dart';

final class _ViewKeeper extends Notifier<SettingView> {
  @override
  SettingView build() => settingViewOf(const Settings(theme: 'dark-plus'));

  void keep(SettingView view) => state = view;
}

void main() {
  TestDefaultBinaryMessenger messenger(WidgetTester tester) =>
      tester.binding.defaultBinaryMessenger;

  Future<Object?> send(WidgetTester tester, String method, [Object? subject]) async {
    Object? answer;
    await messenger(tester).handlePlatformMessage(
      settingChannel.name,
      settingChannel.codec.encodeMethodCall(MethodCall(method, subject)),
      (reply) => answer = settingChannel.codec.decodeEnvelope(reply!),
    );
    return answer;
  }

  List<MethodCall> recordCalls(WidgetTester tester) {
    final calls = <MethodCall>[];
    messenger(tester).setMockMethodCallHandler(settingChannel, (call) async {
      calls.add(call);
      return call.method == 'introduce' ? 1500 : null;
    });
    addTearDown(() => messenger(tester).setMockMethodCallHandler(settingChannel, null));
    return calls;
  }

  testWidgets('the program answers the window and tells it what changed', (tester) async {
    final calls = recordCalls(tester);
    final desk = RecordingDesk();
    final keeper = NotifierProvider<_ViewKeeper, SettingView>(_ViewKeeper.new);
    final container = ProviderContainer(
      overrides: [
        settingDeskProvider.overrideWithValue(desk),
        settingViewProvider.overrideWith((ref) => ref.watch(keeper)),
      ],
    );
    addTearDown(container.dispose);

    final window = container.listen(settingWindowProvider, (_, _) {});
    await window.read().open();
    expect(calls.single.method, 'open');

    await window.read().dress(title: 'Settings', look: Look.night);
    expect(calls.last.method, 'dress');
    expect(calls.last.arguments, {'title': 'Settings', 'isDark': true, 'room': 0x17212D});

    await send(tester, 'begin');
    expect(calls.last.method, 'show');

    await send(tester, 'change', const Settings(fontSize: 19).toJson());
    expect(desk.changed!.fontSize, 19);

    expect(await send(tester, 'introduce', 'man3'), 2000);
    expect(desk.introduced, [VoiceChoice.man3]);

    container.read(keeper.notifier).keep(settingViewOf(const Settings(fontSize: 21)));
    await tester.pump(const Duration(milliseconds: 1));
    final shown = SettingView.fromJson(jsonOf(calls.last.arguments));
    expect((calls.last.method, shown.settings.fontSize), ('show', 21));
  });

  testWidgets('the window shows what the program tells it and sends the wishes back', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(760, 510)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final calls = recordCalls(tester);
    MethodCall last(String method) => calls.lastWhere((call) => call.method == method);

    await tester.pumpWidget(SettingWindowApp(looks: Looks.own));
    expect(calls.single.method, 'begin');

    await send(tester, 'show', settingViewOf(const Settings(theme: 'dark-plus')).toJson());
    await tester.pump();

    await tester.tap(find.text('Dark+'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dracula'));
    expect(Settings.fromJson(jsonOf(last('change').arguments)).theme, 'dracula');

    await tester.tap(find.text('Voice'));
    await tester.pump();
    await tester.tap(find.bySemanticsLabel('Play'));
    expect(last('introduce').arguments, 'woman4');
    await tester.pumpAndSettle();

    await tester.tap(find.text('Editor'));
    await tester.pump();
    await send(tester, 'show', settingViewOf(const Settings(fontSize: 20)).toJson());
    await tester.pump();
    expect(find.text('20'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    expect(calls.last.method, 'close');
  });
}
