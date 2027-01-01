import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../text/span.dart';
import '../theme/code-font.dart';
import '../theme/look.dart';
import '../theme/type.dart';
import '../walk/performer.dart';
import '../walk/wayfinder.dart';

typedef _Part = ({int remark, int? span});

final class RemarkText extends ConsumerStatefulWidget {
  const RemarkText(this.remarks, {required this.style, super.key});

  final List<Remark> remarks;
  final TextStyle style;

  @override
  ConsumerState<RemarkText> createState() => _RemarkTextState();
}

final class _RemarkTextState extends ConsumerState<RemarkText> {
  final Map<_Part, TapGestureRecognizer> _taps = {};
  _Part? _hovered;

  @override
  void dispose() {
    for (final tap in _taps.values) {
      tap.dispose();
    }
    super.dispose();
  }

  // Flutter tells a span about the pointer even after the text is gone.
  void _hover(_Part? part) {
    if (mounted && _hovered != part) setState(() => _hovered = part);
  }

  TextSpan _link(_Part part, String text, TextStyle style, VoidCallback onTap) => TextSpan(
    text: text,
    style: style,
    recognizer: (_taps[part] ??= TapGestureRecognizer())..onTap = onTap,
    onEnter: (_) => _hover(part),
    onExit: (_) => _hover(null),
  );

  static FontWeight? _weightOf(SpanStyle style) => style == SpanStyle.strong ? Type.semibold : null;

  TextSpan _spanOf(int index, Look look) {
    final (:text, :place) = widget.remarks[index];
    final wayfinder = ref.read(wayfinderProvider);
    final whole = (remark: index, span: null);
    TextStyle styleOf(_Part part, Color color) => TextStyle(
      color: color,
      decoration: _hovered == part ? TextDecoration.underline : null,
      decorationColor: color,
    );
    return TextSpan(
      children: [
        for (final (position, (:style, :text)) in readSpans(text).indexed)
          if (style == SpanStyle.code)
            _link(
              (remark: index, span: position),
              text,
              styleOf((remark: index, span: position), look.person).copyWith(
                fontFamily: CodeFont.of(context).family,
                fontSize: widget.style.fontSize! * 0.92,
              ),
              () => wayfinder.follow(text, from: place),
            )
          else if (place != null)
            _link(
              whole,
              text,
              styleOf(whole, widget.style.color!).copyWith(fontWeight: _weightOf(style)),
              () => unawaited(wayfinder.lookAgain(place)),
            )
          else
            TextSpan(
              text: text,
              style: styleOf(whole, widget.style.color!).copyWith(fontWeight: _weightOf(style)),
            ),
        if (index < widget.remarks.length - 1) const TextSpan(text: ' '),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    return Text.rich(
      TextSpan(
        children: [
          for (var index = 0; index < widget.remarks.length; index++) _spanOf(index, look),
        ],
      ),
      style: widget.style,
    );
  }
}
