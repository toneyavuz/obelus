import 'dart:math';

import 'line-range.dart';

const quoteLimit = 200;
const _contextLines = 3;

final _lineEnd = RegExp(r'\r?\n');

final class Anchor {
  const Anchor({
    required this.range,
    required this.quote,
    required this.before,
    required this.after,
  });

  final LineRange range;
  final String quote;
  final String before;
  final String after;

  Anchor movedTo(LineRange range) =>
      Anchor(range: range, quote: quote, before: before, after: after);
}

enum AnchorState { inPlace, moved, changed }

final class AnchorPlacement {
  const AnchorPlacement(this.range, this.state);

  final LineRange range;
  final AnchorState state;
}

List<String> splitLines(String text) => text.split(_lineEnd);

Anchor createAnchor(List<String> lines, LineRange range) {
  final start = range.startLine - 1;
  final quoteEnd = min(range.endLine, start + quoteLimit);
  return Anchor(
    range: range,
    quote: lines.sublist(start, min(quoteEnd, lines.length)).join('\n'),
    before: lines.sublist(max(0, start - _contextLines), start).join('\n'),
    after: lines
        .sublist(min(quoteEnd, lines.length), min(quoteEnd + _contextLines, lines.length))
        .join('\n'),
  );
}

List<String> _toBlock(String text) => text.isEmpty ? const [] : text.split('\n');

bool _isSameLine(List<String> lines, int index, String line) =>
    index >= 0 && index < lines.length && lines[index].trimRight() == line.trimRight();

List<int> _findBlock(List<String> lines, List<String> block) => [
  for (var index = 0; index + block.length <= lines.length; index++)
    if (block.indexed.every((item) => _isSameLine(lines, index + item.$1, item.$2))) index,
];

int? _nearest(Iterable<int> indexes, int target) {
  int? best;
  for (final index in indexes) {
    if (best == null || (index - target).abs() < (best - target).abs()) best = index;
  }
  return best;
}

int _contextScore(
  List<String> lines,
  int index,
  int quoteLength,
  List<String> before,
  List<String> after,
) {
  final above = before.indexed.where(
    (item) => _isSameLine(lines, index - before.length + item.$1, item.$2),
  );
  final below = after.indexed.where(
    (item) => _isSameLine(lines, index + quoteLength + item.$1, item.$2),
  );
  return above.length + below.length;
}

AnchorPlacement placeAnchor(Anchor anchor, List<String> lines) {
  final quote = anchor.quote.split('\n');
  final before = _toBlock(anchor.before);
  final after = _toBlock(anchor.after);
  final original = anchor.range.startLine - 1;
  final span = anchor.range.endLine - anchor.range.startLine;

  final scores = {
    for (final index in _findBlock(lines, quote))
      index: _contextScore(lines, index, quote.length, before, after),
  };
  if (scores.isNotEmpty) {
    final bestScore = scores.values.reduce(max);
    final best = _nearest(scores.keys.where((index) => scores[index] == bestScore), original)!;
    return AnchorPlacement(
      LineRange(best + 1, best + 1 + span),
      best == original ? AnchorState.inPlace : AnchorState.moved,
    );
  }

  final lastLine = max(lines.length, 1);
  final startLine = min(_estimateStart(lines, before, after, original, span) + 1, lastLine);
  return AnchorPlacement(
    LineRange(startLine, min(startLine + span, lastLine)),
    AnchorState.changed,
  );
}

int _estimateStart(
  List<String> lines,
  List<String> before,
  List<String> after,
  int original,
  int span,
) {
  if (before.isNotEmpty) {
    final above = _nearest(_findBlock(lines, before), original - before.length);
    if (above != null) return above + before.length;
  }
  if (after.isNotEmpty) {
    final below = _nearest(_findBlock(lines, after), original + span + 1);
    if (below != null) return max(0, below - span - 1);
  }
  return original;
}
