final class LineRange {
  const LineRange(this.startLine, this.endLine);

  const LineRange.single(int line) : this(line, line);

  final int startLine;
  final int endLine;

  int get length => endLine - startLine + 1;

  bool contains(int line) => line >= startLine && line <= endLine;

  @override
  bool operator ==(Object other) =>
      other is LineRange && other.startLine == startLine && other.endLine == endLine;

  @override
  int get hashCode => Object.hash(startLine, endLine);

  @override
  String toString() => startLine == endLine ? '$startLine' : '$startLine-$endLine';
}
