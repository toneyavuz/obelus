import 'package:flutter/widgets.dart';

import '../shared/pressable.dart';
import '../theme/look.dart';
import '../theme/type.dart';

final class Act extends StatelessWidget {
  const Act(this.label, this.onPressed, {super.key});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    return Pressable(
      onPressed: onPressed,
      label: label,
      builder: (context, {required isHovered}) => Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(0, 4, 14, 4),
        child: Text(
          label,
          style: Type.body.copyWith(
            color: isHovered ? look.ink : look.person,
            fontWeight: Type.medium,
          ),
        ),
      ),
    );
  }
}
