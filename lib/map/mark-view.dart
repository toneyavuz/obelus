import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:obelus_core/obelus_core.dart';

import '../shared/file-icon.dart';
import '../shared/pressable.dart';
import '../theme/file-icon-theme.dart';
import '../theme/look.dart';
import 'map-surface.dart';
import 'map-text.dart';
import 'map-view-kind.dart';
import 'mark-layout.dart';

const _zoomTime = Duration(milliseconds: 340);

final class MarkView extends StatefulWidget {
  const MarkView({
    required this.layout,
    required this.size,
    required this.top,
    required this.folder,
    required this.kind,
    required this.nameOf,
    required this.pictureOf,
    required this.colorOf,
    required this.pointed,
    required this.here,
    required this.hovered,
    required this.onFile,
    required this.onFolder,
    super.key,
  });

  static const margin = 4.0;
  static const iconGap = 5.0;

  final MarkLayout layout;
  final Size size;
  final double top;
  final String? folder;
  final MapViewKind kind;
  final String Function(ProjectPart part) nameOf;
  final FilePicture? Function(ProjectPart part) pictureOf;
  final Map<String, Color> colorOf;
  final Set<String> pointed;
  final String? here;
  final ValueNotifier<String?> hovered;
  final ValueChanged<String> onFile;
  final ValueChanged<String> onFolder;

  @override
  State<MarkView> createState() => _MarkViewState();
}

final class _MarkViewState extends State<MarkView> with SingleTickerProviderStateMixin {
  late final _clock = AnimationController(vsync: this, duration: _zoomTime, value: 1);
  late final _zoom = CurvedAnimation(parent: _clock, curve: Curves.easeInOutCubic);
  late final _names = CurvedAnimation(parent: _clock, curve: const Interval(0.5, 1));
  Map<String, Rect> _before = const {};

  @override
  void didUpdateWidget(MarkView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.folder == widget.folder && oldWidget.kind == widget.kind) return;
    final start = MediaQuery.disableAnimationsOf(context) ? widget : oldWidget;
    final move = Offset(0, start.top - widget.top);
    _before = {for (final (:file, :place) in start.layout.marks) file.path: place.shift(move)};
    _clock.forward(from: 0);
  }

  @override
  void dispose() {
    _zoom.dispose();
    _names.dispose();
    _clock.dispose();
    super.dispose();
  }

  void _open(ProjectPart part) {
    if (_clock.isAnimating) return;
    part.isFile ? widget.onFile(part.path) : widget.onFolder(part.path);
  }

  void _openAt(Offset point) {
    final mark = widget.layout.markAt(point);
    if (mark != null && !_clock.isAnimating) widget.onFile(mark.file.path);
  }

  @override
  Widget build(BuildContext context) {
    final MarkView(:layout, :size, :hovered) = widget;
    return SizedBox.fromSize(
      size: size + const Offset(2 * MarkView.margin, 2 * MarkView.margin),
      child: Stack(
        children: [
          Positioned(
            left: MarkView.margin,
            top: MarkView.margin,
            child: MapSurface(
              size: size,
              pathAt: (point) => layout.markAt(point)?.file.path,
              hovered: hovered,
              onPressed: _openAt,
              painter: _MarkPainter(
                layout: layout,
                look: Look.of(context),
                colorOf: widget.colorOf,
                pointed: widget.pointed,
                here: widget.here,
                hovered: hovered,
                before: _before,
                zoom: _zoom,
              ),
            ),
          ),
          for (final (:part, :place) in layout.headings)
            Positioned(
              left: place.left,
              top: place.top,
              width: place.width + 2 * MarkView.margin,
              height: place.height + 2 * MarkView.margin,
              child: FadeTransition(
                opacity: _names,
                child: _Heading(
                  name: widget.nameOf(part),
                  picture: widget.pictureOf(part),
                  onHovered: ({required isHovered}) => hovered.value = isHovered ? part.path : null,
                  onPressed: () => _open(part),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

final class _Heading extends StatelessWidget {
  const _Heading({
    required this.name,
    required this.picture,
    required this.onHovered,
    required this.onPressed,
  });

  final String name;
  final FilePicture? picture;
  final void Function({required bool isHovered}) onHovered;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    return MouseRegion(
      onEnter: (_) => onHovered(isHovered: true),
      onExit: (_) => onHovered(isHovered: false),
      child: Pressable(
        onPressed: onPressed,
        label: name,
        radius: 5,
        builder: (context, {required isHovered}) => Container(
          padding: const EdgeInsets.all(MarkView.margin),
          decoration: BoxDecoration(
            color: isHovered ? look.hover : null,
            borderRadius: BorderRadius.circular(5),
          ),
          child: Row(
            spacing: MarkView.iconGap,
            children: [
              if (picture case final picture?) FileIcon(picture),
              Expanded(
                child: Text.rich(
                  headingSpan(name, look),
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

final class _MarkPainter extends CustomPainter {
  _MarkPainter({
    required this.layout,
    required this.look,
    required this.colorOf,
    required this.pointed,
    required this.here,
    required this.hovered,
    required this.before,
    required this.zoom,
  }) : super(repaint: Listenable.merge([hovered, zoom]));

  final MarkLayout layout;
  final Look look;
  final Map<String, Color> colorOf;
  final Set<String> pointed;
  final String? here;
  final ValueNotifier<String?> hovered;
  final Map<String, Rect> before;
  final Animation<double> zoom;

  @override
  void paint(Canvas canvas, Size size) {
    for (final (:file, :place) in layout.marks) {
      final color = _colorOf(file.path);
      final start = before[file.path];
      final shown = start == null ? place : Rect.lerp(start, place, zoom.value)!;
      canvas.drawRRect(
        RRect.fromRectAndRadius(shown, Radius.circular(min(layout.corner, shown.width / 2))),
        Paint()..color = start == null ? color.withValues(alpha: color.a * zoom.value) : color,
      );
      if (file.path == here && zoom.isCompleted) _paintHere(canvas, place);
    }
  }

  void _paintHere(Canvas canvas, Rect place) {
    final edge = Paint()
      ..color = look.ink
      ..strokeWidth = 1.5;
    final cell = Rect.fromCenter(
      center: place.center,
      width: layout.cell.width,
      height: layout.cell.height,
    );
    if (layout.cell.width == layout.cell.height) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(cell, Radius.circular(layout.corner)),
        edge..style = PaintingStyle.stroke,
      );
    } else {
      canvas.drawLine(
        cell.topCenter - const Offset(0, 3),
        cell.bottomCenter + const Offset(0, 3),
        edge,
      );
    }
  }

  Color _colorOf(String path) {
    final under = hovered.value;
    if (under != null && (path == under || isInFolder(path, under))) return look.ink;
    final color = colorOf[path] ?? look.tile;
    if (pointed.isEmpty) return color;
    if (!pointed.contains(path)) return color.withValues(alpha: 0.5);
    return color == look.tile ? look.companion : color;
  }

  @override
  bool shouldRepaint(_MarkPainter oldDelegate) => true;
}
