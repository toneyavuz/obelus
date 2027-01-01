import 'code-place.dart';

final class TalkLine {
  const TalkLine({required this.text, required this.isReviewer, this.place});

  final String text;
  final bool isReviewer;
  final CodePlace? place;
}

final class TalkEnd {
  const TalkEnd({required this.at, required this.lines});

  final DateTime at;
  final List<TalkLine> lines;
}
