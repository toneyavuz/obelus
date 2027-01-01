import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:obelus/voice/sound-shape.dart';

void main() {
  test('shows where a sound is loud, measured by its loudest part', () {
    final samples = Float32List(2000)
      ..fillRange(0, 1000, 0.1)
      ..fillRange(1000, 2000, 0.2);
    final shape = SoundShape.ofSound((samples: samples, sampleRate: 1000));
    expect(shape.length, const Duration(seconds: 2));
    expect(shape.levelBetween(0, 0.4), closeTo(0.5, 0.01));
    expect(shape.levelBetween(0.6, 1), closeTo(1, 0.01));
  });

  test('rises and falls with the words when the sound is not known', () {
    final shape = SoundShape.ofWords('the register closes');
    final levels = [for (var at = 0; at < 9; at++) shape.levelBetween(at / 9, (at + 1) / 9)];
    expect(levels.toSet().length, greaterThan(4));
    expect(levels.every((level) => level > 0 && level <= 1), isTrue);
  });

  test('waits flat until the sound is made', () {
    final shape = SoundShape.awaited('the register closes');
    expect(shape.isAwaited, isTrue);
    expect(shape.levelBetween(0, 1), lessThan(0.2));
  });
}
