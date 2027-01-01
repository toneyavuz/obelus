import 'dart:math';
import 'dart:ui';

import 'package:obelus_core/obelus_core.dart';

const markHeadingHeight = 18.0;

typedef FileMark = ({FileEntry file, Rect place});

typedef MarkHeading = ({ProjectPart part, Rect place});

final class MarkLayout {
  const MarkLayout(this.marks, this.headings, {required this.cell, required this.corner});

  final List<FileMark> marks;
  final List<MarkHeading> headings;
  final Size cell;
  final double corner;

  double get bottom =>
      marks.fold(0.0, (most, mark) => max(most, mark.place.center.dy)) + cell.height / 2;

  FileMark? markAt(Offset point) => marks
      .where(
        (mark) =>
            (mark.place.center.dy - point.dy).abs() <= cell.height / 2 &&
            (mark.place.center.dx - point.dx).abs() <= cell.width / 2,
      )
      .firstOrNull;
}
