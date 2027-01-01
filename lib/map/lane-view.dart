import 'package:flutter/widgets.dart';
import 'package:obelus_core/obelus_core.dart';

import '../shared/pressable.dart';
import '../theme/look.dart';
import '../theme/type.dart';
import '../walk/walk.dart';
import 'map-surface.dart';
import 'map-text.dart';
import 'story-lanes.dart';

const _titleLeft = 26.0;
const _titleMargin = 4.0;

final class LaneView extends StatelessWidget {
  const LaneView({
    required this.stories,
    required this.lanes,
    required this.width,
    required this.current,
    required this.hovered,
    required this.onStation,
    super.key,
  });

  final List<Story> stories;
  final StoryLanes lanes;
  final double width;
  final Walk? current;
  final ValueNotifier<String?> hovered;
  final void Function(Story story, int index) onStation;

  int _reachedIn(Story story) => switch (current) {
    Walk(story: Story(:final title), :final index) when title == story.title => index,
    _ => 0,
  };

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    final size = Size(width, lanes.height);
    return SizedBox.fromSize(
      size: size,
      child: Stack(
        children: [
          MapSurface(
            size: size,
            pathAt: (point) => lanes.stationAt(point)?.stop.path,
            hovered: hovered,
            onPressed: (point) {
              if (lanes.stationAt(point) case final station?) {
                onStation(stories[station.story], station.index);
              }
            },
            painter: _LanePainter(
              stories: stories,
              lanes: lanes,
              look: look,
              current: current,
              hovered: hovered,
            ),
          ),
          for (final (index, story) in stories.indexed)
            Positioned(
              left: _titleLeft - _titleMargin,
              top: index * laneHeight,
              child: _StoryTitle(
                title: story.title,
                color: look.storyColor(index),
                onPressed: () => onStation(story, _reachedIn(story)),
              ),
            ),
        ],
      ),
    );
  }
}

final class _StoryTitle extends StatelessWidget {
  const _StoryTitle({required this.title, required this.color, required this.onPressed});

  final String title;
  final Color color;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    return Pressable(
      onPressed: onPressed,
      label: title,
      radius: 5,
      builder: (context, {required isHovered}) => Container(
        padding: const EdgeInsets.symmetric(horizontal: _titleMargin),
        decoration: BoxDecoration(
          color: isHovered ? look.hover : look.room,
          borderRadius: BorderRadius.circular(5),
        ),
        child: Text(
          title,
          style: Type.body.copyWith(color: color, fontWeight: Type.semibold),
        ),
      ),
    );
  }
}

final class _LanePainter extends CustomPainter {
  _LanePainter({
    required this.stories,
    required this.lanes,
    required this.look,
    required this.current,
    required this.hovered,
  }) : super(repaint: hovered);

  final List<Story> stories;
  final StoryLanes lanes;
  final Look look;
  final Walk? current;
  final ValueNotifier<String?> hovered;

  @override
  void paint(Canvas canvas, Size size) {
    _paintCrossings(canvas);
    for (final (index, story) in stories.indexed) {
      final color = look.storyColor(index);
      final isCurrent = story.title == current?.story.title;
      final stations = lanes.of(index).toList();
      canvas.drawPath(
        Path()..addPolygon([for (final station in stations) station.place], false),
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = isCurrent ? 5 : 3
          ..strokeCap = StrokeCap.round,
      );
      for (final station in stations) {
        final isHere = isCurrent && station.index == current?.index;
        final isHovered = station.stop.path == hovered.value;
        final isBig = station.isShared || isHere || isHovered;
        canvas
          ..drawCircle(station.place, isBig ? 9 : 6, Paint()..color = color)
          ..drawCircle(
            station.place,
            isBig ? 5 : 3,
            Paint()..color = isHere ? look.ink : look.room,
          );
        writeOn(
          canvas,
          station.stop.title,
          lanes.nameRoomOf(station),
          Type.small.copyWith(color: isHere || isHovered ? look.ink : look.inkSoft),
          ground: look.room,
        );
      }
    }
  }

  void _paintCrossings(Canvas canvas) {
    final byPath = <String, List<Station>>{};
    for (final station in lanes.stations.where((station) => station.isShared)) {
      byPath.putIfAbsent(station.stop.path, () => []).add(station);
    }
    for (final MapEntry(key: path, value: stations) in byPath.entries) {
      final isHovered = path == hovered.value;
      canvas.drawPath(
        Path()..addPolygon([for (final station in stations) station.place], false),
        Paint()
          ..color = isHovered ? look.ink : look.inkFaint
          ..style = PaintingStyle.stroke
          ..strokeWidth = isHovered ? 3 : 2,
      );
    }
  }

  @override
  bool shouldRepaint(_LanePainter oldDelegate) => true;
}
