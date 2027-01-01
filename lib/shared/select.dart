import 'package:flutter/widgets.dart';

import '../theme/look.dart';
import '../theme/type.dart';
import 'dropdown.dart';
import 'field-size.dart';
import 'icon.dart';
import 'menu-list.dart';
import 'pressable.dart';

typedef SelectOption<Value> = ({Value value, String name});

final class Select<Value> extends StatefulWidget {
  const Select({
    required this.label,
    required this.groups,
    required this.chosen,
    required this.onChosen,
    this.isTriedOn = false,
    this.width = 240,
    this.alignsEnd = false,
    super.key,
  });

  final String label;
  final List<List<SelectOption<Value>>> groups;
  final Value chosen;
  final ValueChanged<Value> onChosen;
  final bool isTriedOn;
  final double width;
  final bool alignsEnd;

  @override
  State<Select<Value>> createState() => _SelectState();
}

final class _SelectState<Value> extends State<Select<Value>> {
  late Value _before = widget.chosen;
  bool _isDecided = false;

  void _open() {
    _before = widget.chosen;
    _isDecided = false;
  }

  void _tryOn(Value value) {
    if (widget.isTriedOn && value != widget.chosen) widget.onChosen(value);
  }

  void _takeBack() {
    if (!_isDecided && _before != widget.chosen) widget.onChosen(_before);
  }

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    final Select(:label, :groups, :chosen, :onChosen) = widget;
    final name = [
      for (final option in groups.expand((group) => group))
        if (option.value == chosen) option.name,
    ].firstOrNull;
    return SizedBox(
      width: widget.width,
      child: Dropdown(
        minWidth: widget.width,
        alignsEnd: widget.alignsEnd,
        onOpened: _open,
        onClosed: _takeBack,
        anchorBuilder: (context, toggle, {required isOpen}) => Pressable(
          onPressed: toggle,
          label: '$label, ${name ?? chosen}',
          isExpanded: isOpen,
          radius: fieldRadius,
          builder: (context, {required isHovered}) => Container(
            height: fieldHeight,
            padding: const EdgeInsetsDirectional.only(start: 10, end: 7),
            decoration: BoxDecoration(
              color: look.raised,
              border: Border.all(color: isHovered || isOpen ? look.inkFaint : look.edge),
              borderRadius: BorderRadius.circular(fieldRadius),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    name ?? '$chosen',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Type.body.copyWith(color: look.ink),
                  ),
                ),
                ObelusIcon(Glyph.chevronDown, color: look.inkSoft),
              ],
            ),
          ),
        ),
        menuBuilder: (context, close) => MenuList(
          entries: [
            for (final (index, group) in groups.indexed)
              for (final (position, (:value, :name)) in group.indexed)
                MenuEntry(
                  label: name,
                  isCurrent: value == chosen,
                  startsGroup: index > 0 && position == 0,
                  onFocused: () => _tryOn(value),
                  onSelected: () {
                    _isDecided = true;
                    close();
                    onChosen(value);
                  },
                ),
          ],
        ),
      ),
    );
  }
}
