import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:obelus/voice/natural-voice.dart';
import 'package:obelus/voice/sound-player.dart';
import 'package:obelus/voice/spoken-sound.dart';
import 'package:obelus/voice/voice-maker.dart';

final class FakeMaker implements VoiceMaker {
  final List<VoiceOrder> orders = [];
  final Map<String, Completer<SpokenSound>> _making = {};
  bool isClosed = false;
  int drops = 0;

  @override
  Future<SpokenSound> make(VoiceOrder order) {
    orders.add(order);
    return (_making[order.text] = Completer()).future;
  }

  void finish(String text) =>
      _making[text]!.complete((samples: Float32List(text.length), sampleRate: 44100));

  @override
  void dropOrders() => drops++;

  @override
  void close() => isClosed = true;
}

final class FakePlayer implements SoundPlayer {
  final List<int> played = [];
  Completer<void> opening = Completer()..complete();
  bool isOpen = false;
  int stops = 0;

  @override
  Duration position = Duration.zero;

  @override
  Future<void> open() {
    isOpen = true;
    return opening.future;
  }

  @override
  Future<void> play(SpokenSound sound) async => played.add(sound.samples.length);

  @override
  void hold() {}

  @override
  void goOn() {}

  @override
  Future<void> stop() async => stops++;

  @override
  void close() {}
}

void main() {
  test('takes the silence around the words away and speaks up', () {
    final quiet = Float32List(3000)..fillRange(1000, 2000, 0.3);
    final (:samples, :sampleRate) = tighten((samples: quiet, sampleRate: 1000));
    expect(sampleRate, 1000);
    expect(samples.length, 30 + 1000 + 199);
    expect(samples[30], closeTo(0.6, 0.001));
    expect(tighten((samples: Float32List(500), sampleRate: 1000)).samples, isEmpty);
  });

  late FakeMaker maker;
  late FakePlayer player;
  late NaturalVoice voice;
  late int speaker;

  setUp(() {
    maker = FakeMaker();
    player = FakePlayer();
    speaker = 3;
    voice = NaturalVoice(speaker: () => speaker, openMaker: () async => maker, player: player);
  });

  tearDown(() => voice.close());

  test('makes a prepared sentence only once and knows how long it is', () async {
    final preparing = voice.prepare('Bir.', 'tr-TR');
    final saying = voice.say('Bir.', 'tr-TR');
    await pumpEventQueue();
    expect(maker.orders, [(text: 'Bir.', language: 'tr', speaker: 3)]);
    maker.finish('Bir.');
    expect((await preparing).length, const Duration(microseconds: 4 * 1000000 ~/ 44100));
    await saying;
    expect(player.played, [4]);
  });

  test('opens the loudspeaker while the first words are being made', () async {
    unawaited(voice.prepare('Bir.', 'tr-TR'));
    await pumpEventQueue();
    expect(player.isOpen, isTrue);
    expect(player.played, isEmpty);
    maker.finish('Bir.');
  });

  test('speaks a prepared sentence anew when the person chose another voice', () async {
    unawaited(voice.prepare('Bir.', 'tr-TR'));
    await pumpEventQueue();
    maker.finish('Bir.');
    speaker = 7;
    final saying = voice.say('Bir.', 'tr-TR');
    await pumpEventQueue();
    maker.finish('Bir.');
    await saying;
    expect([for (final order in maker.orders) order.speaker], [3, 7]);
    expect(maker.isClosed, isFalse);
  });

  test('does not play what was stopped while it was being made', () async {
    final saying = voice.say('Uzun bir cümle.', 'tr-TR');
    await pumpEventQueue();
    await voice.stop();
    maker.finish('Uzun bir cümle.');
    await saying;
    expect(player.played, isEmpty);
    expect(player.stops, 1);
    expect(maker.drops, 1);
  });

  test('does not play what was stopped while the loudspeaker was being opened', () async {
    player.opening = Completer();
    final saying = voice.say('Bir.', 'tr-TR');
    await pumpEventQueue();
    maker.finish('Bir.');
    await pumpEventQueue();
    await voice.stop();
    player.opening.complete();
    await saying;
    expect(player.played, isEmpty);
  });

  test('opens the voice again after it broke', () async {
    var openings = 0;
    voice = NaturalVoice(
      speaker: () => speaker,
      openMaker: () async {
        if (openings++ == 0) throw const VoiceFailure('broken');
        return maker;
      },
      player: player,
    );
    await expectLater(voice.say('Bir.', 'tr-TR'), throwsA(isA<VoiceFailure>()));
    final saying = voice.say('Bir.', 'tr-TR');
    await pumpEventQueue();
    maker.finish('Bir.');
    await saying;
    expect(player.played, [4]);
  });

  test('has a sentence at hand when it is wanted again', () async {
    final saying = voice.say('Evet.', 'tr-TR');
    await pumpEventQueue();
    maker.finish('Evet.');
    await saying;
    await voice.stop();
    await voice.say('Evet.', 'tr-TR');
    expect(player.played, [5, 5]);
    expect(maker.orders, hasLength(1));
  });

  test('goes on making the coming sentences while one is cut', () async {
    unawaited(voice.prepare('Bir.', 'tr-TR'));
    final saying = voice.say('Bir.', 'tr-TR');
    await pumpEventQueue();
    await voice.cut();
    maker.finish('Bir.');
    await saying;
    expect(player.played, isEmpty);
    expect(maker.drops, 0);
  });
}
