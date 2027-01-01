import 'dart:math';
import 'dart:ui';

import 'package:obelus_core/obelus_core.dart';

import 'mark-layout.dart';

const _widestPitch = 16.0;
const _narrowestPitch = 9.0;
const _squareShare = 0.83;
const _cornerShare = 0.16;
const _headingGap = 6.0;
const _partGap = 28.0;
const _rowGap = 26.0;
const _columnsToRows = 2;

MarkLayout layoutSquares(
  List<ProjectPart> parts,
  Size size, {
  required double Function(ProjectPart part) headingWidth,
}) {
  final headingWidths = parts.map(headingWidth).toList();
  MarkLayout place(double pitch) => _place(parts, headingWidths, pitch, size.width);
  for (var pitch = _widestPitch; pitch > _narrowestPitch; pitch--) {
    final layout = place(pitch);
    if (layout.bottom <= size.height) return layout;
  }
  return place(_narrowestPitch);
}

MarkLayout _place(List<ProjectPart> parts, List<double> headingWidths, double pitch, double width) {
  final side = pitch * _squareShare;
  final marks = <FileMark>[];
  final headings = <MarkHeading>[];
  var left = 0.0;
  var top = 0.0;
  var tallest = 0.0;
  for (final (index, part) in parts.indexed) {
    final headingWidth = min(headingWidths[index], width);
    final columns = min(sqrt(part.files.length * _columnsToRows).ceil(), max(1, width ~/ pitch));
    final partWidth = max(headingWidth, columns * pitch);
    if (left > 0 && left + partWidth > width) {
      left = 0;
      top += tallest + _rowGap;
      tallest = 0;
    }
    headings.add((part: part, place: Rect.fromLTWH(left, top, headingWidth, markHeadingHeight)));
    final squaresTop = top + markHeadingHeight + _headingGap;
    for (final (position, file) in part.files.indexed) {
      marks.add((
        file: file,
        place: Rect.fromLTWH(
          left + position % columns * pitch,
          squaresTop + position ~/ columns * pitch,
          side,
          side,
        ),
      ));
    }
    final rows = (part.files.length / columns).ceil();
    tallest = max(tallest, markHeadingHeight + _headingGap + rows * pitch);
    left += partWidth + _partGap;
  }
  return MarkLayout(marks, headings, cell: Size.square(pitch), corner: pitch * _cornerShare);
}
