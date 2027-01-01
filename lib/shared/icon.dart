import 'package:flutter/widgets.dart';

enum Glyph {
  arrowDown(0xEA9A),
  arrowLeft(0xEA9B),
  arrowRight(0xEA9C),
  arrowUp(0xEAA1),
  check(0xEAB2),
  chevronDown(0xEAB4),
  chevronUp(0xEAB7),
  close(0xEA76),
  microphone(0xEC12),
  folder(0xEA83),
  history(0xEA82),
  settings(0xEB51),
  play(0xEB2C),
  pause(0xEAD1),
  back(0xEB8E),
  forward(0xEACF),
  repeat(0xEAD2),
  stop(0xEAD7);

  const Glyph(this.code);

  final int code;
}

final class ObelusIcon extends StatelessWidget {
  const ObelusIcon(this.glyph, {this.size = 16, this.color, super.key});

  final Glyph glyph;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox.square(
      dimension: size,
      child: Center(
        child: Text(
          String.fromCharCode(glyph.code),
          textScaler: TextScaler.noScaling,
          overflow: TextOverflow.visible,
          style: TextStyle(fontFamily: 'Codicon', fontSize: size, height: 1, color: color),
        ),
      ),
    ),
  );
}

final class ObelusMark extends StatelessWidget {
  const ObelusMark({this.size = 32, super.key});

  final double size;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: const _MarkPainter());
}

final class _MarkPainter extends CustomPainter {
  const _MarkPainter();

  static const _gold = Color(0xFFDCAE3F);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 32);
    final body = Path()
      ..addPolygon(const [
        Offset(10, 2),
        Offset(22, 2),
        Offset(30, 10),
        Offset(30, 22),
        Offset(22, 30),
        Offset(10, 30),
        Offset(2, 22),
        Offset(2, 10),
      ], true);
    final gold = Paint()..color = _gold;
    canvas
      ..drawPath(body, Paint()..color = const Color(0xFF23272F))
      ..drawLine(
        const Offset(8.5, 16),
        const Offset(23.5, 16),
        gold
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round,
      )
      ..drawCircle(const Offset(16, 9.75), 2.25, gold)
      ..drawCircle(const Offset(16, 22.25), 2.25, gold);
  }

  @override
  bool shouldRepaint(_MarkPainter oldDelegate) => false;
}
