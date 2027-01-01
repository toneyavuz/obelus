import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart' show Tooltip;

import '../language/generated/copy.dart';
import '../map/map-text.dart' show widthOf;
import '../shared/format.dart';
import '../theme/look.dart';
import '../theme/type.dart';
import '../walk/performer.dart';
import '../walk/telling.dart';
import 'tape-layout.dart';

const _labelHeight = 22.0;
const _barWidth = 2.0;
const _tailWidth = 34.0;

final class TellingTape extends ConsumerStatefulWidget {
  const TellingTape({
    required this.telling,
    required this.position,
    required this.isGrowing,
    super.key,
  });

  static const height = _labelHeight + TapeLayout.waveHeight;

  final Telling telling;
  final ValueListenable<Duration> position;
  final bool isGrowing;

  @override
  ConsumerState<TellingTape> createState() => _TellingTapeState();
}

final class _TellingTapeState extends ConsumerState<TellingTape> {
  int? _hovered;

  static TextStyle _labelStyle(Look look, {required bool isHere}) => Type.body.copyWith(
    color: isHere ? look.ink : look.inkSoft,
    fontSize: 12.5,
    height: 16 / 12.5,
    fontWeight: Type.medium,
  );

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    final copy = Copy.of(context);
    final performer = ref.read(performerProvider.notifier);
    final TellingTape(:telling, :isGrowing) = widget;
    final steps = telling.steps;
    final names = steps.length < 2
        ? [for (final _ in steps) '']
        : [for (final step in steps) nameOfStep(copy, telling, step)];
    return LayoutBuilder(
      builder: (context, constraints) {
        final layout = TapeLayout(
          telling,
          labels: [
            for (final name in names)
              widthOf(TextSpan(text: name, style: _labelStyle(look, isHere: true))) + 1,
          ],
          room: constraints.maxWidth - (isGrowing ? _tailWidth : 0),
        );
        return SizedBox(
          width: layout.width + (isGrowing ? _tailWidth : 0),
          height: TellingTape.height,
          child: Stack(
            children: [
              Positioned.fill(
                top: _labelHeight,
                child: CustomPaint(
                  painter: _TapePainter(
                    telling: telling,
                    layout: layout,
                    position: widget.position,
                    hovered: _hovered,
                    isGrowing: isGrowing,
                    look: look,
                    direction: Directionality.of(context),
                  ),
                ),
              ),
              for (final (index, (:step, :left, :width)) in layout.steps.indexed)
                PositionedDirectional(
                  start: left,
                  top: 0,
                  width: width,
                  child: Text(
                    names[index],
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.ellipsis,
                    style: _labelStyle(
                      look,
                      isHere: telling.nearest >= step.start && telling.nearest < step.end,
                    ),
                  ),
                ),
              for (final (index, place) in layout.sentences.indexed)
                PositionedDirectional(
                  start: place.left,
                  top: _labelHeight,
                  width: place.width,
                  height: place.height,
                  child: _SentenceTarget(
                    text: telling.sentences[index].text,
                    onHovered: ({required isHovered}) =>
                        setState(() => _hovered = isHovered ? index : null),
                    onPressed: () => performer.tellFrom(index),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

String nameOfStep(Copy copy, Telling telling, TellingStep step) {
  final place = step.place;
  if (place == null) {
    return telling.sentences[step.end - 1].isQuestion ? copy.tellingQuestion : copy.tellingGeneral;
  }
  final files = {for (final other in telling.steps) ?other.place?.path};
  return files.length < 2
      ? formatPlace(copy, place.lines)
      : '${place.path.split('/').last} ${place.lines}';
}

final class _SentenceTarget extends StatelessWidget {
  const _SentenceTarget({required this.text, required this.onHovered, required this.onPressed});

  final String text;
  final void Function({required bool isHovered}) onHovered;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final words = text.replaceAll('`', '');
    return Semantics(
      button: true,
      label: words,
      onTap: onPressed,
      child: Tooltip(
        message: words,
        excludeFromSemantics: true,
        preferBelow: false,
        verticalOffset: TapeLayout.waveHeight / 2 + _labelHeight,
        waitDuration: const Duration(milliseconds: 200),
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          onEnter: (_) => onHovered(isHovered: true),
          onExit: (_) => onHovered(isHovered: false),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            onTap: onPressed,
          ),
        ),
      ),
    );
  }
}

final class _TapePainter extends CustomPainter {
  _TapePainter({
    required this.telling,
    required this.layout,
    required this.position,
    required this.hovered,
    required this.isGrowing,
    required this.look,
    required this.direction,
  }) : super(repaint: position);

  final Telling telling;
  final TapeLayout layout;
  final ValueListenable<Duration> position;
  final int? hovered;
  final bool isGrowing;
  final Look look;
  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) {
    if (direction == TextDirection.rtl) {
      canvas
        ..translate(size.width, 0)
        ..scale(-1, 1);
    }
    for (final (index, place) in layout.sentences.indexed) {
      _paintSentence(canvas, index, place);
    }
    if (isGrowing) _paintTail(canvas);
  }

  void _paintSentence(Canvas canvas, int index, Rect place) {
    final shape = telling.sentences[index].shape;
    final told = switch (index - telling.at) {
      < 0 => 1.0,
      > 0 => 0.0,
      _ => min(1.0, position.value.inMicroseconds / max(1, shape.length.inMicroseconds)),
    };
    final (toldColor, comingColor) = switch (null) {
      _ when index == hovered => (look.ink, look.ink),
      _ when index == telling.at => (look.gold, look.inkSoft),
      _ => (look.gold, look.inkFaint),
    };
    final bars = TapeLayout.barsIn(place.width);
    for (var bar = 0; bar < bars; bar++) {
      final (start, end) = (bar / bars, (bar + 1) / bars);
      _paintBar(
        canvas,
        Offset(place.left + (bar + 0.5) * place.width / bars, place.center.dy),
        place.height * shape.levelBetween(start, end),
        (start + end) / 2 <= told ? toldColor : comingColor,
      );
    }
  }

  void _paintTail(Canvas canvas) {
    for (var dot = 0; dot < 3; dot++) {
      canvas.drawCircle(
        Offset(layout.width + 14 + dot * 7, TapeLayout.waveHeight / 2),
        1.5,
        Paint()..color = look.inkSoft,
      );
    }
  }

  static void _paintBar(Canvas canvas, Offset center, double height, Color color) =>
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: center, width: _barWidth, height: max(_barWidth, height)),
          const Radius.circular(_barWidth / 2),
        ),
        Paint()..color = color,
      );

  @override
  bool shouldRepaint(_TapePainter oldDelegate) =>
      oldDelegate.telling != telling ||
      oldDelegate.layout.width != layout.width ||
      oldDelegate.hovered != hovered ||
      oldDelegate.isGrowing != isGrowing ||
      oldDelegate.look != look;
}
