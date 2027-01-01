import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:obelus_core/obelus_core.dart';

import '../voice/sound-shape.dart';

@immutable
final class Sentence {
  const Sentence({required this.text, required this.place, required this.shape});

  final String text;
  final CodePlace? place;
  final SoundShape shape;

  bool get isQuestion => text.endsWith('?') || text.endsWith('？') || text.endsWith('؟');

  Sentence shaped(SoundShape shape) => Sentence(text: text, place: place, shape: shape);
}

typedef TellingStep = ({int start, int end, CodePlace? place});

@immutable
final class Telling {
  const Telling({this.sentences = const [], this.at = 0, this.reached = 0, this.isEarlier = false});

  final List<Sentence> sentences;
  final int at;
  final int reached;
  final bool isEarlier;

  String get text => sentences.map((sentence) => sentence.text).join(' ');

  bool get isOver => at >= sentences.length;

  int get nearest => isOver ? sentences.length - 1 : at;

  List<TellingStep> get steps {
    final steps = <TellingStep>[];
    for (final (index, Sentence(:place)) in sentences.indexed) {
      if (steps.lastOrNull case final last? when last.place == place) {
        steps.last = (start: last.start, end: index + 1, place: place);
      } else {
        steps.add((start: index, end: index + 1, place: place));
      }
    }
    return steps;
  }

  Duration get length => _lengthOf(sentences);

  Duration get lengthBefore => _lengthOf(sentences.take(at));

  Telling withSentences(List<Sentence> sentences) =>
      Telling(sentences: sentences, at: at, reached: reached, isEarlier: isEarlier);

  Telling movedTo(int at, {int? reached}) => Telling(
    sentences: sentences,
    at: at,
    reached: max(this.reached, reached ?? at),
    isEarlier: isEarlier,
  );

  static Duration _lengthOf(Iterable<Sentence> sentences) =>
      sentences.fold(Duration.zero, (sum, sentence) => sum + sentence.shape.length);
}
