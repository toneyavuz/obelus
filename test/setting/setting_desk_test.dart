import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:obelus/language/language.dart';
import 'package:obelus/setting/setting-desk.dart';
import 'package:obelus/setting/setting-store.dart';
import 'package:obelus/setting/setting-view.dart';
import 'package:obelus/voice/hearing.dart';
import 'package:obelus/voice/voice-choice.dart';
import 'package:obelus/walk/cue.dart';
import 'package:obelus/walk/performer.dart';

import '../../packages/obelus_core/test/support/project_fixture.dart';
import '../support/app_fixture.dart';

const _sample = 'Merhaba, ben Claude. Bu kodu birlikte gezelim.';

void main() {
  late AppFixture app;

  SettingDesk desk() => app.container.read(settingDeskProvider);

  setUp(() async {
    app = await AppFixture.start();
    await app.project('shop', {'src/main.ts': 'open();\n'});
  });

  tearDown(() => app.end());

  test('lets the chosen voice speak, also when nobody listens', () async {
    expect(await desk().introduce(VoiceChoice.man1), const Duration(seconds: 2));
    await until(() => app.voice.spoken.isNotEmpty);
    expect(app.container.read(settingsProvider).voice, VoiceChoice.man1);
    expect(app.voice.spoken, [_sample]);
    app.voice.finish();
    await pumpEventQueue();
    expect(app.hearing.told, isEmpty);
  });

  test('keeps the microphone closed while voices follow each other', () async {
    await app.container.read(hearingProvider.notifier).start('tr-TR');
    app.container.read(performerProvider.notifier).add(const Speak('Burada açılıyor.'));
    await until(() => app.voice.spoken.length == 1);

    await desk().introduce(VoiceChoice.man1);
    await until(() => app.voice.spoken.length == 2);
    expect(app.hearing.told.last, 'paused');

    await desk().introduce(VoiceChoice.woman2);
    await until(() => app.voice.spoken.length == 3);
    expect(app.hearing.told.last, 'paused');

    app.voice.finish();
    await until(() => app.hearing.told.last == 'listening');
    expect(app.voice.spoken, ['Burada açılıyor.', _sample, _sample]);
  });

  test('lets only the last of two voices speak', () async {
    app.voice.making = Completer();
    final first = desk().introduce(VoiceChoice.man1);
    final second = desk().introduce(VoiceChoice.woman2);
    app.voice.making.complete();
    expect(await first, isNull);
    expect(await second, isNotNull);
    await until(() => app.voice.spoken.isNotEmpty);
    app.voice.finish();
    await pumpEventQueue();
    expect(app.voice.spoken, [_sample]);
  });

  test('tells the window about every change', () async {
    final shown = <SettingView>[];
    app.container.listen(settingViewProvider, (_, view) => shown.add(view));
    desk().change(const Settings(language: Language.english, fontSize: 20));
    await pumpEventQueue();
    expect((shown.last.settings.language, shown.last.settings.fontSize), (Language.english, 20));
  });
}
