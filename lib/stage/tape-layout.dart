import 'dart:math';
import 'dart:ui';

import '../walk/telling.dart';

const _widthOfSecond = 24.0;
const _sentenceGap = 8.0;
const _stepGap = 26.0;
const _barPitch = 4.0;

typedef TapeStep = ({TellingStep step, double left, double width});

final class TapeLayout {
  TapeLayout._({required this.sentences, required this.steps, required this.width});

  factory TapeLayout(Telling telling, {required List<double> labels, required double room}) {
    final steps = telling.steps;
    final gaps =
        (steps.length - 1) * _stepGap + (telling.sentences.length - steps.length) * _sentenceGap;
    final seconds = telling.length.inMilliseconds / Duration.millisecondsPerSecond;
    final scale = min(_widthOfSecond, max(0.0, room - gaps) / max(seconds, 0.1));
    double widthOf(int sentence) => max(
      _barPitch,
      telling.sentences[sentence].shape.length.inMilliseconds /
          Duration.millisecondsPerSecond *
          scale,
    );

    var spare = room - gaps;
    for (var index = 0; index < telling.sentences.length; index++) {
      spare -= widthOf(index);
    }
    final sentences = <Rect>[];
    final places = <TapeStep>[];
    var left = 0.0;
    for (final (index, step) in steps.indexed) {
      if (index > 0) left += _stepGap;
      final start = left;
      for (var sentence = step.start; sentence < step.end; sentence++) {
        if (sentence > step.start) left += _sentenceGap;
        final width = widthOf(sentence);
        sentences.add(Rect.fromLTWH(left, 0, width, waveHeight));
        left += width;
      }
      final missing = min(max(0.0, spare), max(0.0, labels[index] - (left - start)));
      spare -= missing;
      left += missing;
      places.add((step: step, left: start, width: left - start));
    }
    return TapeLayout._(sentences: sentences, steps: places, width: left);
  }

  static const waveHeight = 34.0;

  final List<Rect> sentences;
  final List<TapeStep> steps;
  final double width;

  static int barsIn(double width) => max(1, width ~/ _barPitch);
}
