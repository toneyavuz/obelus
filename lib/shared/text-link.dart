import 'package:flutter/widgets.dart';

import '../theme/look.dart';
import '../theme/type.dart';
import 'pressable.dart';

final class TextLink extends StatelessWidget {
  const TextLink(this.label, {required this.onPressed, super.key});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    return Pressable(
      onPressed: onPressed,
      label: label,
      radius: 3,
      builder: (context, {required isHovered}) => Text(
        label,
        style: Type.small.copyWith(
          color: look.ink,
          fontWeight: Type.medium,
          decoration: TextDecoration.underline,
          decorationColor: isHovered ? look.ink : look.edge,
        ),
      ),
    );
  }
}
