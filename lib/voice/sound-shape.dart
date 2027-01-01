import 'dart:math';
import 'dart:typed_data';

import 'spoken-sound.dart';

const _step = Duration(milliseconds: 50);
const _timeOfLetter = Duration(milliseconds: 65);
const _quietest = 0.12;

final class SoundShape {
  const SoundShape({required this.length, required this.levels});

  SoundShape.awaited(String text) : this(length: _timeOfLetter * text.length, levels: const []);

  // A voice of the computer does not hand out its sound, so the words stand in for it.
  SoundShape.ofWords(String text)
    : this(
        length: _timeOfLetter * text.length,
        levels: [for (final word in text.split(' ')) ..._swellOf(word)],
      );

  factory SoundShape.ofSound(SpokenSound sound) {
    final (:samples, :sampleRate) = sound;
    final size = sampleRate * _step.inMilliseconds ~/ Duration.millisecondsPerSecond;
    final levels = [
      for (var start = 0; start < samples.length; start += size)
        _loudnessOf(samples, start, min(start + size, samples.length)),
    ];
    final loudest = levels.fold(0.0, max);
    return SoundShape(
      length: Duration(microseconds: samples.length * Duration.microsecondsPerSecond ~/ sampleRate),
      levels: [
        for (final level in levels) loudest == 0 ? _quietest : max(_quietest, level / loudest),
      ],
    );
  }

  final Duration length;
  final List<double> levels;

  bool get isAwaited => levels.isEmpty;

  double levelBetween(double start, double end) {
    if (isAwaited) return _quietest;
    final first = (start * levels.length).floor().clamp(0, levels.length - 1);
    final last = (end * levels.length).ceil().clamp(first + 1, levels.length);
    return levels.getRange(first, last).reduce(max);
  }

  static Iterable<double> _swellOf(String word) sync* {
    final peak = 0.5 + 0.5 * sin(word.length * 1.7).abs();
    for (var letter = 0; letter < word.length; letter++) {
      yield max(_quietest, peak * sin(pi * (letter + 0.5) / word.length));
    }
    yield _quietest;
  }

  static double _loudnessOf(Float32List samples, int start, int end) {
    var sum = 0.0;
    for (var index = start; index < end; index++) {
      sum += samples[index] * samples[index];
    }
    return sqrt(sum / (end - start));
  }
}
