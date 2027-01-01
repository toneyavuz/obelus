import 'package:flutter/widgets.dart';

import '../theme/look.dart';
import '../theme/type.dart';
import 'field-size.dart';
import 'icon.dart';
import 'pressable.dart';

enum ButtonLook { outlined, primary, danger }

final class ObelusButton extends StatelessWidget {
  const ObelusButton({
    required this.label,
    required this.onPressed,
    this.look = ButtonLook.outlined,
    this.isLarge = false,
    this.isDefault = false,
    this.tooltip,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final ButtonLook look;
  final bool isLarge;
  final bool isDefault;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    return Pressable(
      onPressed: onPressed,
      label: label,
      tooltip: tooltip,
      hasAutofocus: isDefault,
      builder: (context, {required isHovered}) {
        final (background, ink, border) = switch (this.look) {
          ButtonLook.primary => (look.ink, look.room, null),
          ButtonLook.danger => (look.danger, Look.onDanger, null),
          ButtonLook.outlined => (
            isHovered ? look.hover : look.raised,
            look.ink,
            Border.all(color: look.edge),
          ),
        };
        return Opacity(
          opacity: onPressed == null ? 0.45 : 1,
          child: Container(
            height: isLarge ? 40 : fieldHeight,
            padding: EdgeInsets.symmetric(horizontal: isLarge ? 18 : 14),
            decoration: BoxDecoration(
              color: background,
              border: border,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(
              widthFactor: 1,
              child: Text(
                label,
                maxLines: 1,
                style: Type.body.copyWith(color: ink, fontWeight: Type.medium),
              ),
            ),
          ),
        );
      },
    );
  }
}

final class IconAction extends StatelessWidget {
  const IconAction({
    required this.glyph,
    required this.tooltip,
    required this.onPressed,
    this.size = 34,
    this.color,
    super.key,
  });

  final Glyph glyph;
  final String tooltip;
  final VoidCallback? onPressed;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    return Pressable(
      onPressed: onPressed,
      tooltip: tooltip,
      builder: (context, {required isHovered}) => Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isHovered ? look.hover : null,
          borderRadius: BorderRadius.circular(8),
        ),
        child: ObelusIcon(glyph, color: onPressed == null ? look.edge : color ?? look.inkSoft),
      ),
    );
  }
}
