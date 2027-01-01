import 'dart:math';
import 'dart:ui';

import 'package:obelus_core/obelus_core.dart';

const laneHeight = 84.0;
const _lineTop = 38.0;
const _firstStation = 10.0;
const _widestStep = 190.0;
const _narrowestStep = 74.0;
const _reach = 14.0;
const _nameOffset = Offset(16, 9);
const _nameGap = 24.0;
const _nameHeight = 18.0;

typedef Station = ({int story, int index, Stop stop, Offset place, bool isShared});

typedef _Visit = ({String path, int time});

final class StoryLanes {
  const StoryLanes(this.stations, this.step, this.height);

  final List<Station> stations;
  final double step;
  final double height;

  Station? stationAt(Offset point) => stations
      .where(
        (station) =>
            (station.place - point).distance <= _reach || nameRoomOf(station).contains(point),
      )
      .firstOrNull;

  Rect nameRoomOf(Station station) =>
      (station.place + _nameOffset) & Size(step - _nameGap, _nameHeight);

  Iterable<Station> of(int story) => stations.where((station) => station.story == story);
}

StoryLanes layoutStories(List<Story> stories, double width) {
  final visits = stories.map(_visitsOf).toList();
  final columns = _columnsOf(visits);
  final storiesOf = <String, Set<int>>{};
  for (final (index, story) in stories.indexed) {
    for (final stop in story.stops) {
      storiesOf.putIfAbsent(stop.path, () => {}).add(index);
    }
  }
  final widest = columns.expand((own) => own).fold(0, max);
  final step = ((width - 2 * _firstStation) / max(1, widest + 1)).clamp(
    _narrowestStep,
    _widestStep,
  );
  return StoryLanes(
    [
      for (final (lane, story) in stories.indexed)
        for (final (index, stop) in story.stops.indexed)
          (
            story: lane,
            index: index,
            stop: stop,
            place: Offset(
              _firstStation + columns[lane][index] * step,
              lane * laneHeight + _lineTop,
            ),
            isShared: storiesOf[stop.path]!.length > 1,
          ),
    ],
    step,
    stories.length * laneHeight,
  );
}

List<_Visit> _visitsOf(Story story) {
  final times = <String, int>{};
  return [
    for (final Stop(:path) in story.stops)
      (path: path, time: times.update(path, (time) => time + 1, ifAbsent: () => 0)),
  ];
}

List<List<int>> _columnsOf(List<List<_Visit>> stories) {
  var columnOf = <_Visit, int>{};
  final aligned = <List<_Visit>>[];
  for (final story in stories) {
    final together = _align([...aligned, story], columnOf);
    if (together == null) continue;
    columnOf = together;
    aligned.add(story);
  }
  return [
    for (final story in stories)
      story.fold(<int>[], (columns, visit) {
        final next = columns.isEmpty ? 0 : columns.last + 1;
        return columns..add(max(columnOf[visit] ?? 0, next));
      }),
  ];
}

Map<_Visit, int>? _align(List<List<_Visit>> stories, Map<_Visit, int> known) {
  final columnOf = {...known};
  final mostRounds = known.length + stories.last.length + 1;
  for (var round = 0; round < mostRounds; round++) {
    var isSettled = true;
    for (final story in stories) {
      var next = 0;
      for (final visit in story) {
        final column = max(columnOf[visit] ?? 0, next);
        if (columnOf[visit] != column) {
          columnOf[visit] = column;
          isSettled = false;
        }
        next = column + 1;
      }
    }
    if (isSettled) return columnOf;
  }
  return null;
}
