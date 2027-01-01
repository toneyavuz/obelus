import 'code-place.dart';
import 'line-range.dart';

final class Stop {
  const Stop({required this.path, required this.title, this.lines});

  final String path;
  final String title;
  final LineRange? lines;

  CodePlace get place => (path: path, lines: lines);
}

final class Story {
  const Story({required this.title, required this.example, required this.stops});

  final String title;
  final String example;
  final List<Stop> stops;

  Story withStops(List<Stop> added) =>
      Story(title: title, example: example, stops: [...stops, ...added]);
}
