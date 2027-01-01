import 'dart:math';

import 'line-range.dart';

const _mostSteps = 1500;

final class LineChange {
  const LineChange({required this.at, required this.count, required this.before});

  final int at;
  final int count;
  final List<String> before;

  LineRange? get lines => count == 0 ? null : LineRange(at, at + count - 1);
}

List<LineChange> changesBetween(List<String> before, List<String> after) {
  final shortest = min(before.length, after.length);
  var start = 0;
  while (start < shortest && before[start] == after[start]) {
    start++;
  }
  var end = 0;
  while (end < shortest - start &&
      before[before.length - 1 - end] == after[after.length - 1 - end]) {
    end++;
  }
  final old = before.sublist(start, before.length - end);
  final now = after.sublist(start, after.length - end);
  final kept = _keptPairs(old, now)..add((old: old.length, now: now.length));
  final changes = <LineChange>[];
  var (oldAt, nowAt) = (0, 0);
  for (final pair in kept) {
    if (pair.old > oldAt || pair.now > nowAt) {
      changes.add(
        LineChange(
          at: start + nowAt + 1,
          count: pair.now - nowAt,
          before: old.sublist(oldAt, pair.old),
        ),
      );
    }
    (oldAt, nowAt) = (pair.old + 1, pair.now + 1);
  }
  return changes;
}

typedef _Pair = ({int old, int now});

// The shortest way from one text to the other, after Myers: http://www.xmailserver.org/diff2.pdf.
// Texts that have too little in common are taken for one change.
List<_Pair> _keptPairs(List<String> old, List<String> now) {
  if (old.isEmpty || now.isEmpty) return [];
  final most = min(old.length + now.length, _mostSteps);
  final reach = {1: 0};
  final trail = <Map<int, int>>[];
  for (var steps = 0; steps <= most; steps++) {
    trail.add({...reach});
    for (var lane = -steps; lane <= steps; lane += 2) {
      var x = _comesFromAbove(reach, lane, steps) ? reach[lane + 1]! : reach[lane - 1]! + 1;
      while (x < old.length && x - lane < now.length && old[x] == now[x - lane]) {
        x++;
      }
      reach[lane] = x;
      if (x >= old.length && x - lane >= now.length) return _walkBack(trail, old, now);
    }
  }
  return [];
}

bool _comesFromAbove(Map<int, int> reach, int lane, int steps) =>
    lane == -steps || (lane != steps && reach[lane - 1]! < reach[lane + 1]!);

List<_Pair> _walkBack(List<Map<int, int>> trail, List<String> old, List<String> now) {
  final pairs = <_Pair>[];
  var (x, y) = (old.length, now.length);
  for (var steps = trail.length - 1; steps >= 0; steps--) {
    final reach = trail[steps];
    final lane = x - y;
    final from = _comesFromAbove(reach, lane, steps) ? lane + 1 : lane - 1;
    final fromX = steps == 0 ? 0 : reach[from]!;
    final fromY = steps == 0 ? 0 : fromX - from;
    while (x > fromX && y > fromY) {
      x--;
      y--;
      pairs.add((old: x, now: y));
    }
    (x, y) = (fromX, fromY);
  }
  return pairs.reversed.toList();
}
