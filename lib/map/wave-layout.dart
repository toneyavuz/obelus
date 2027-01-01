import 'dart:math';
import 'dart:ui';

import 'package:obelus_core/obelus_core.dart';

import 'mark-layout.dart';

const _waveHeights = [54.0, 40.0, 28.0];
const _rowGapShare = 0.3;
const _partGap = 18.0;
const _widestPitch = 6.0;
const _narrowestPitch = 1.6;
const _pitchStep = 0.2;
const _shortestBar = 3.0;
const _shortestPart = 120.0;

MarkLayout layoutWave(
  List<ProjectPart> parts,
  Size size, {
  required double Function(ProjectPart part) headingWidth,
}) {
  final headingWidths = parts.map(headingWidth).toList();
  final longest = parts
      .expand((part) => part.files)
      .fold(1, (most, file) => max(most, file.lineCount));
  MarkLayout place(double pitch, double waveHeight) =>
      _place(parts, headingWidths, longest, pitch, waveHeight, size.width);
  bool fits(double waveHeight) => place(_narrowestPitch, waveHeight).bottom <= size.height;
  final waveHeight = _waveHeights.firstWhere(fits, orElse: () => _waveHeights.last);
  final room = max(size.height, place(_narrowestPitch, waveHeight).bottom);
  var pitch = _widestPitch;
  while (pitch > _narrowestPitch && place(pitch, waveHeight).bottom > room) {
    pitch = max(_narrowestPitch, pitch - _pitchStep);
  }
  return place(pitch, waveHeight);
}

MarkLayout _place(
  List<ProjectPart> parts,
  List<double> headingWidths,
  int longest,
  double pitch,
  double waveHeight,
  double width,
) {
  final rowHeight = markHeadingHeight + waveHeight * (1 + _rowGapShare);
  final bars = <FileMark>[];
  final headings = <MarkHeading>[];
  var left = 0.0;
  var row = 0;
  for (final (index, part) in parts.indexed) {
    final headingWidth = min(headingWidths[index], width);
    final needed = max(headingWidth, min(part.files.length * pitch, _shortestPart));
    if (left > 0 && left + needed > width) {
      left = 0;
      row++;
    }
    headings.add((
      part: part,
      place: Rect.fromLTWH(left, row * rowHeight, headingWidth, markHeadingHeight),
    ));
    final start = left;
    for (final file in part.files) {
      if (left + pitch > width) {
        left = 0;
        row++;
      }
      final share = log(file.lineCount + 1) / log(longest + 1);
      final height = max(_shortestBar, share * share * waveHeight);
      bars.add((
        file: file,
        place: Rect.fromCenter(
          center: Offset(left + pitch / 2, row * rowHeight + markHeadingHeight + waveHeight / 2),
          width: max(1, pitch * 0.62),
          height: height,
        ),
      ));
      left += pitch;
    }
    if (left >= start) left = max(left, start + headingWidth);
    left += _partGap;
  }
  return MarkLayout(bars, headings, cell: Size(pitch, waveHeight), corner: pitch / 2);
}
