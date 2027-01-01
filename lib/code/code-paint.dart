import 'package:flutter/widgets.dart';

import '../theme/look.dart';
import 'code-color.dart';
import 'code-metrics.dart';

TextSpan paintCode(
  String text,
  List<CodeToken> tokens, {
  required TextStyle style,
  required Look look,
}) {
  String part(int start, int end) => text.contains('\t')
      ? displayOf(text).substring(displayColumn(text, start), displayColumn(text, end))
      : text.substring(start, end);

  final spans = <TextSpan>[];
  var at = 0;
  for (final (:start, :end, :scope) in tokens) {
    if (end > text.length || start < at) continue;
    if (start > at) spans.add(TextSpan(text: part(at, start)));
    spans.add(TextSpan(text: part(start, end), style: look.code[scope]));
    at = end;
  }
  if (at < text.length) spans.add(TextSpan(text: part(at, text.length)));
  return TextSpan(
    children: spans,
    style: style.copyWith(color: look.ink),
  );
}
