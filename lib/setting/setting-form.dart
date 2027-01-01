import 'package:flutter/widgets.dart';

import '../shared/field-size.dart';
import '../theme/look.dart';
import '../theme/type.dart';

const _labelWidth = 128.0;

final class SettingForm extends StatelessWidget {
  const SettingForm(this.rows, {super.key});

  final List<Widget> rows;

  @override
  Widget build(BuildContext context) =>
      Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 14, children: rows);
}

final class SettingRow extends StatelessWidget {
  const SettingRow({
    required this.label,
    required this.child,
    this.note,
    this.noteColor,
    super.key,
  });

  final String label;
  final Widget child;
  final String? note;
  final Color? noteColor;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: _labelWidth,
          height: fieldHeight,
          alignment: AlignmentDirectional.centerStart,
          child: Text('$label:', style: Type.body.copyWith(color: look.ink)),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 6,
            children: [
              ConstrainedBox(
                constraints: const BoxConstraints(minHeight: fieldHeight),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  heightFactor: 1,
                  child: child,
                ),
              ),
              if (note case final note?)
                Text(note, style: Type.small.copyWith(color: noteColor ?? look.inkSoft)),
            ],
          ),
        ),
      ],
    );
  }
}

final class SettingFact extends StatelessWidget {
  const SettingFact(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: Type.body.copyWith(color: Look.of(context).ink, fontFeatures: Type.numbers),
  );
}

final class SettingGroup extends StatelessWidget {
  const SettingGroup(this.title, {super.key});

  final String title;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Row(
        spacing: 12,
        children: [
          Text(
            title,
            style: Type.body.copyWith(color: look.ink, fontWeight: Type.medium),
          ),
          Expanded(child: Container(height: 1, color: look.rule)),
        ],
      ),
    );
  }
}
