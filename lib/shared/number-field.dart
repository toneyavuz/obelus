import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart'
    show InputBorder, InputDecoration, Material, TextField;

import '../theme/look.dart';
import '../theme/type.dart';
import 'field-size.dart';
import 'icon.dart';
import 'pressable.dart';

const _width = 76.0;
const _mostLetters = 3;

final class NumberField extends StatefulWidget {
  const NumberField({
    required this.label,
    required this.moreLabel,
    required this.lessLabel,
    required this.value,
    required this.least,
    required this.most,
    required this.onChanged,
    this.step = 1,
    super.key,
  });

  final String label;
  final String moreLabel;
  final String lessLabel;
  final num value;
  final num least;
  final num most;
  final num step;
  final ValueChanged<num> onChanged;

  @override
  State<NumberField> createState() => _NumberFieldState();
}

final class _NumberFieldState extends State<NumberField> {
  late final _text = TextEditingController(text: _written(widget.value));
  late final _focus = FocusNode(debugLabel: 'number')..addListener(_onFocus);

  @override
  void didUpdateWidget(NumberField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != oldWidget.value && !_focus.hasFocus) _text.text = _written(widget.value);
  }

  bool get _isWhole => widget.step is int;

  String _written(num value) => value.toStringAsFixed(_isWhole ? 0 : 1);

  num? _numberIn(String text) => num.tryParse(text.replaceFirst(',', '.'));

  @override
  void dispose() {
    _focus.dispose();
    _text.dispose();
    super.dispose();
  }

  void _onFocus() {
    if (!_focus.hasFocus) _text.text = _written(widget.value);
    setState(() {});
  }

  void _read(String text) {
    final number = _numberIn(text);
    if (number == null || number < widget.least || number > widget.most) return;
    widget.onChanged(number);
  }

  void _step(int steps) {
    final number = (_numberIn(_text.text) ?? widget.value) + steps * widget.step;
    _text.text = _written(number.clamp(widget.least, widget.most));
    widget.onChanged(_numberIn(_text.text)!);
  }

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.arrowUp): () => _step(1),
        const SingleActivator(LogicalKeyboardKey.arrowDown): () => _step(-1),
      },
      child: Container(
        width: _width,
        height: fieldHeight,
        padding: const EdgeInsetsDirectional.only(start: 10, end: 2),
        decoration: BoxDecoration(
          color: look.raised,
          border: Border.all(color: _focus.hasFocus ? look.pointEdge : look.edge),
          borderRadius: BorderRadius.circular(fieldRadius),
        ),
        child: Row(
          children: [
            Expanded(
              child: Semantics(
                label: widget.label,
                child: Material(
                  color: const Color(0x00000000),
                  child: TextField(
                    controller: _text,
                    focusNode: _focus,
                    onChanged: _read,
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(_isWhole ? r'\d' : r'[\d.,]')),
                      LengthLimitingTextInputFormatter(_mostLetters),
                    ],
                    cursorColor: look.person,
                    style: Type.body.copyWith(color: look.ink, fontFeatures: Type.numbers),
                    decoration: const InputDecoration(isCollapsed: true, border: InputBorder.none),
                  ),
                ),
              ),
            ),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _Step(Glyph.chevronUp, label: widget.moreLabel, onPressed: () => _step(1)),
                _Step(Glyph.chevronDown, label: widget.lessLabel, onPressed: () => _step(-1)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

final class _Step extends StatelessWidget {
  const _Step(this.glyph, {required this.label, required this.onPressed});

  final Glyph glyph;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    return Pressable(
      onPressed: onPressed,
      label: label,
      radius: 2,
      builder: (context, {required isHovered}) => SizedBox(
        width: 20,
        height: 13,
        child: Center(
          child: ObelusIcon(glyph, size: 12, color: isHovered ? look.ink : look.inkSoft),
        ),
      ),
    );
  }
}
