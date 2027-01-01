import 'package:flutter/widgets.dart';

import '../theme/look.dart';
import '../voice/voice-choice.dart';
import '../voice/voice-shape.dart';

final class VoiceWave extends StatelessWidget {
  const VoiceWave({required this.voice, required this.spoken, super.key});

  static const _size = Size(double.infinity, 26);

  final VoiceChoice voice;
  final Animation<double> spoken;

  @override
  Widget build(BuildContext context) {
    final levels = voiceShapes[voice];
    if (levels == null) return const SizedBox.shrink();
    final look = Look.of(context);
    return CustomPaint(
      size: _size,
      painter: _WavePainter(
        levels: levels,
        spoken: spoken,
        color: look.inkFaint,
        spokenColor: look.gold,
      ),
    );
  }
}

final class _WavePainter extends CustomPainter {
  _WavePainter({
    required this.levels,
    required this.spoken,
    required this.color,
    required this.spokenColor,
  }) : super(repaint: spoken);

  final List<int> levels;
  final Animation<double> spoken;
  final Color color;
  final Color spokenColor;

  @override
  void paint(Canvas canvas, Size size) {
    final step = size.width / levels.length;
    for (final (index, level) in levels.indexed) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset((index + 0.5) * step, size.height / 2),
            width: step * 0.62,
            height: size.height * level / highestLevel,
          ),
          Radius.circular(step / 2),
        ),
        Paint()..color = (index + 0.5) / levels.length <= spoken.value ? spokenColor : color,
      );
    }
  }

  @override
  bool shouldRepaint(_WavePainter oldDelegate) =>
      oldDelegate.levels != levels ||
      oldDelegate.color != color ||
      oldDelegate.spokenColor != spokenColor;
}
