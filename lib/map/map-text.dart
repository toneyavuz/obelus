import 'package:flutter/widgets.dart';

import '../theme/look.dart';
import '../theme/type.dart';

TextSpan headingSpan(String name, Look look) {
  final start = name.lastIndexOf('/') + 1;
  return TextSpan(
    style: Type.body.copyWith(color: look.inkSoft, fontSize: 12.5, height: 16 / 12.5),
    children: [
      TextSpan(text: name.substring(0, start)),
      TextSpan(
        text: name.substring(start),
        style: TextStyle(color: look.ink, fontWeight: Type.medium),
      ),
    ],
  );
}

double widthOf(TextSpan span) {
  final painter = TextPainter(text: span, textDirection: TextDirection.ltr)..layout();
  final width = painter.width;
  painter.dispose();
  return width;
}

void writeOn(Canvas canvas, String text, Rect room, TextStyle style, {required Color ground}) {
  final painter = TextPainter(
    text: TextSpan(text: text, style: style),
    textDirection: TextDirection.ltr,
    maxLines: 1,
    ellipsis: '…',
  )..layout(maxWidth: room.width);
  canvas.drawRect((room.topLeft & painter.size).inflate(3), Paint()..color = ground);
  painter
    ..paint(canvas, room.topLeft)
    ..dispose();
}
