import 'package:flutter_test/flutter_test.dart';
import 'package:obelus/companion/companion.dart';
import 'package:obelus/voice/hearing.dart';
import 'package:obelus/voice/sound-output.dart';
import 'package:obelus/voice/voice-session.dart';
import 'package:obelus/walk/performer.dart';

import '../../packages/obelus_core/test/support/project_fixture.dart';
import '../support/app_fixture.dart';

void main() {
  late AppFixture app;

  setUp(() async {
    app = await AppFixture.start();
    await app.project('shop', {'src/main.ts': 'open();\n'});
    await app.container.read(voiceSessionProvider).toggle();
    await app.untilAsked(1);
  });

  tearDown(() => app.end());

  test('lets Claude begin when the microphone is opened for the first time', () {
    expect(
      app.companionTalk.asked.single,
      contains('<event>The program opened on this project.</event>'),
    );
  });

  test('says the answer aloud, one sentence after the other, and does not hear itself', () async {
    app.hearing.told.clear();
    app.companionTalk
      ..say('Bu bir dükkân. Nereden başlayalım?')
      ..endTurn();
    await until(() => app.voice.spoken.length == 1);
    expect(app.container.read(performerProvider).sentence, 'Bu bir dükkân.');
    expect(app.hearing.told, ['paused']);
    app.voice.finish();
    await until(() => app.voice.spoken.length == 2);
    app.voice.finish();
    await until(() => app.hearing.told.last == 'listening');
    expect(app.voice.spoken, ['Bu bir dükkân.', 'Nereden başlayalım?']);
  });

  test('passes on what the person says', () async {
    app.companionTalk
      ..say('Nereden başlayalım?')
      ..endTurn();
    await until(() => app.voice.spoken.isNotEmpty);
    app.voice.finish();
    app.hearing.say('satıştan başlayalım');
    await app.untilAsked(2);
    expect(app.companionTalk.asked.last, endsWith('<reviewer>satıştan başlayalım</reviewer>'));
  });

  test('goes back, rests and goes on when the person says so', () async {
    app.companionTalk
      ..say('Bir. İki. Üç.')
      ..endTurn();
    await until(() => app.voice.spoken.length == 1);
    app.voice.finish();
    await until(() => app.voice.spoken.lastOrNull == 'İki.');
    app.hearing.say('Tekrar söyle.');
    await until(() => app.voice.spoken.length == 3);
    expect(app.voice.spoken.last, 'Bir.');
    app.hearing.say('dur');
    await until(() => !app.container.read(performerProvider).isRunning);
    app.hearing.say('devam et');
    await until(() => app.voice.spoken.length == 4);
    expect(app.voice.spoken.last, 'Bir.');
    expect(app.companionTalk.asked, hasLength(1));
  });

  test('passes "go on" to Claude when nothing is waiting to be said', () async {
    app.companionTalk
      ..say('Bir.')
      ..endTurn();
    await until(() => app.voice.spoken.length == 1);
    app.voice.finish();
    await until(() => !app.container.read(performerProvider).isRunning);
    app.hearing.say('devam et');
    await app.untilAsked(2);
    expect(app.companionTalk.asked.last, endsWith('<reviewer>devam et</reviewer>'));
  });

  group('with a headset', () {
    setUp(() async {
      app.output = (name: 'buds', isHeadset: true);
      await app.container.read(canTalkOverProvider.notifier).look();
      app.companionTalk.say('Gün burada kapanıyor ama kayıt yazılmıyor. Devamı var.');
      await until(() => app.voice.spoken.length == 1);
      expect(app.hearing.told.last, 'overhearing');
    });

    test('Claude waits while the person speaks and gives way to what was said', () async {
      app.hearing.hearPartly('…');
      await until(() => app.voice.isHeld);
      app.hearing
        ..hearPartly('')
        ..say('dur, kasa ne oluyor');
      await until(() => app.companionTalk.interruptions == 1);
      app.companionTalk.endTurn();
      await app.untilAsked(2);
      expect(app.companionTalk.asked.last, endsWith('<reviewer>dur, kasa ne oluyor</reviewer>'));
      expect(app.voice.spoken, hasLength(1));
    });

    test('Claude goes on after a cough', () async {
      app.hearing.hearPartly('…');
      await until(() => app.voice.isHeld);
      app.hearing.hearPartly('');
      await until(() => !app.voice.isHeld);
      expect(app.companionTalk.interruptions, 0);
    });

    test('Claude stops listening while it speaks once it has heard itself', () async {
      app.hearing.say('gün burada kapanıyor ama kayıt');
      await until(() => !app.container.read(canTalkOverProvider));
      app.voice.finish();
      await until(() => app.voice.spoken.length == 2);
      expect(app.companionTalk.interruptions, 0);
      expect(app.hearing.told.last, 'paused');
      await app.container.read(canTalkOverProvider.notifier).look();
      expect(app.container.read(canTalkOverProvider), isFalse);
      app.output = (name: 'other buds', isHeadset: true);
      await app.container.read(canTalkOverProvider.notifier).look();
      expect(app.container.read(canTalkOverProvider), isTrue);
    });
  });

  test('keeps the screen on while there is talk, and closes a forgotten microphone', () async {
    app
      ..patience = (
        screen: const Duration(milliseconds: 60),
        microphone: const Duration(milliseconds: 250),
      )
      ..container.invalidate(patienceProvider);
    app.companionTalk
      ..say('Bu bir dükkân.')
      ..endTurn();
    await until(() => app.voice.spoken.isNotEmpty);
    expect(app.screenWishes.last, isTrue);
    app.voice.finish();
    await until(() => !app.screenWishes.last);
    expect(app.container.read(hearingProvider).isOn, isTrue);
    await until(() => !app.container.read(hearingProvider).isOn);
  });

  test('stops listening when the person says so, without asking Claude', () async {
    app.companionTalk.endTurn();
    await until(() => !app.container.read(companionProvider).isThinking);
    app.hearing.say('mikrofonu kapat');
    await until(() => app.hearing.told.last == 'off');
    expect(app.companionTalk.asked, hasLength(1));
  });
}
