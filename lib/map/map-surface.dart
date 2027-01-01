import 'package:flutter/widgets.dart';

final class MapSurface extends StatelessWidget {
  const MapSurface({
    required this.size,
    required this.painter,
    required this.pathAt,
    required this.hovered,
    required this.onPressed,
    super.key,
  });

  final Size size;
  final CustomPainter painter;
  final String? Function(Offset point) pathAt;
  final ValueNotifier<String?> hovered;
  final ValueChanged<Offset> onPressed;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: hovered,
    builder: (context, path, child) => MouseRegion(
      cursor: path == null ? MouseCursor.defer : SystemMouseCursors.click,
      onHover: (event) => hovered.value = pathAt(event.localPosition),
      onExit: (_) => hovered.value = null,
      child: child,
    ),
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapUp: (details) => onPressed(details.localPosition),
      child: CustomPaint(size: size, painter: painter),
    ),
  );
}
