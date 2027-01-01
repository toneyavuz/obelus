import 'package:flutter/widgets.dart';

import '../theme/look.dart';
import '../theme/type.dart';
import 'field-size.dart';
import 'icon.dart';
import 'pressable.dart';

const _side = 16.0;

final class CheckBox extends StatelessWidget {
  const CheckBox({
    required this.label,
    required this.isChecked,
    required this.onChanged,
    super.key,
  });

  final String label;
  final bool isChecked;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    return Pressable(
      onPressed: () => onChanged(!isChecked),
      label: label,
      isSelected: isChecked,
      radius: fieldRadius,
      builder: (context, {required isHovered}) => SizedBox(
        height: fieldHeight,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 8,
          children: [
            Container(
              width: _side,
              height: _side,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isChecked ? look.pointEdge : look.raised,
                border: Border.all(
                  color: isChecked
                      ? look.pointEdge
                      : isHovered
                      ? look.inkFaint
                      : look.edge,
                ),
                borderRadius: BorderRadius.circular(3),
              ),
              child: isChecked ? ObelusIcon(Glyph.check, size: 12, color: look.room) : null,
            ),
            Text(label, style: Type.body.copyWith(color: look.ink)),
          ],
        ),
      ),
    );
  }
}
