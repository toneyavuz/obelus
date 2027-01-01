import 'dart:typed_data';

import 'package:flutter/widgets.dart';

import '../theme/code-font.dart';

const _tabSize = 4;

final _wideText = RegExp(r'[^\x00-\u024f\u2000-\u206f]');

String displayOf(String line) {
  if (!line.contains('\t')) return line;
  final shown = StringBuffer();
  for (final unit in line.codeUnits) {
    if (unit == 0x09) {
      shown.write(' ' * (_tabSize - shown.length % _tabSize));
    } else {
      shown.writeCharCode(unit);
    }
  }
  return shown.toString();
}

int displayColumn(String line, int column) =>
    line.contains('\t') ? displayOf(line.substring(0, column)).length : column;

final class CodeMetrics {
  CodeMetrics({required this.font, required this.width, required int lineCount})
    : style = font.style,
      rowHeight = font.rowHeight {
    final probe = TextPainter(
      text: TextSpan(text: '0' * 20, style: style),
      textDirection: TextDirection.ltr,
    )..layout();
    letterWidth = probe.width / 20;
    probe.dispose();
    final digits = lineCount.toString().length;
    numberWidth = 26 + 14 + (digits < 3 ? 3 : digits) * letterWidth;
  }

  static const markWidth = 26.0;
  static const textLead = 18.0;
  static const textTrail = 28.0;
  static const topPadding = 16.0;

  final CodeFont font;
  final double width;
  final TextStyle style;
  final double rowHeight;
  late final double letterWidth;
  late final double numberWidth;

  double get textWidth => width - markWidth - numberWidth - textLead - textTrail;

  TextPainter painterOf(InlineSpan text) =>
      TextPainter(text: text, textDirection: TextDirection.ltr)..layout(maxWidth: textWidth);

  double endOf(String line) {
    final shown = displayOf(line);
    if (_fits(shown)) return shown.length * letterWidth;
    final painter = painterOf(TextSpan(text: shown, style: style));
    final end = painter.computeLineMetrics().last.width;
    painter.dispose();
    return end;
  }

  double heightOf(String line) {
    final shown = displayOf(line);
    if (_fits(shown)) return rowHeight;
    final painter = painterOf(TextSpan(text: shown, style: style));
    final rows = painter.computeLineMetrics().length;
    painter.dispose();
    return rowHeight * rows;
  }

  bool _fits(String shown) => shown.length * letterWidth <= textWidth && !_wideText.hasMatch(shown);
}

final class CodeLayout {
  CodeLayout({required this.lines, required this.metrics}) : _tops = Float64List(lines.length + 1) {
    var top = CodeMetrics.topPadding;
    for (final (index, line) in lines.indexed) {
      _tops[index] = top;
      top += metrics.heightOf(line);
    }
    _tops[lines.length] = top;
  }

  final List<String> lines;
  final CodeMetrics metrics;
  final Float64List _tops;

  double get height => _tops.last;

  double topAt(int index) => _tops[index];

  double heightAt(int index) => _tops[index + 1] - _tops[index];

  double topOf(int line) => _tops[(line - 1).clamp(0, lines.length)];

  double bottomOf(int line) => _tops[line.clamp(0, lines.length)];

  int indexAt(double offset) {
    var low = 0;
    var high = lines.length - 1;
    while (low < high) {
      final middle = (low + high + 1) >> 1;
      _tops[middle] <= offset ? low = middle : high = middle - 1;
    }
    return low;
  }
}
