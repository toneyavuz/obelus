import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show Tooltip;
import 'package:obelus_core/obelus_core.dart';

import '../language/generated/copy.dart';
import '../theme/code-font.dart';
import '../theme/look.dart';
import '../theme/type.dart';

const _width = 4.0;
const _goneHeight = 4.0;
const _mostOldLines = 24;

final class ChangeMark extends StatelessWidget {
  const ChangeMark(this.change, {super.key});

  final LineChange change;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    final copy = Copy.of(context);
    final LineChange(:lines, :before) = change;
    final isGone = lines == null;
    return Tooltip(
      constraints: const BoxConstraints(maxWidth: 760),
      richMessage: TextSpan(
        children: [
          TextSpan(
            text: before.isEmpty ? copy.changeAdded : '${copy.changeBefore}\n',
            style: const TextStyle(fontWeight: Type.semibold),
          ),
          TextSpan(
            text: before.take(_mostOldLines).join('\n'),
            style: TextStyle(fontFamily: CodeFont.of(context).family),
          ),
        ],
      ),
      child: Align(
        alignment: isGone ? Alignment.topCenter : Alignment.center,
        child: Container(
          width: isGone ? null : _width,
          height: isGone ? _goneHeight : null,
          color: look.changed,
        ),
      ),
    );
  }
}
