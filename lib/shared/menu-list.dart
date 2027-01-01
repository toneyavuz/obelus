import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../theme/look.dart';
import '../theme/type.dart';
import 'icon.dart';
import 'pressable.dart';

final class MenuEntry {
  const MenuEntry({
    required this.label,
    required this.onSelected,
    this.detail,
    this.glyph,
    this.isCurrent = false,
    this.startsGroup = false,
    this.onFocused,
  });

  final String label;
  final VoidCallback? onSelected;
  final String? detail;
  final Glyph? glyph;
  final bool isCurrent;
  final bool startsGroup;
  final VoidCallback? onFocused;
}

final class MenuList extends StatefulWidget {
  const MenuList({required this.entries, super.key});

  final List<MenuEntry> entries;

  @override
  State<MenuList> createState() => _MenuListState();
}

final class _MenuListState extends State<MenuList> {
  static const _typingPause = Duration(milliseconds: 800);
  static final _letter = RegExp(r'^[\p{L}\p{N}]$', unicode: true);

  final Map<int, FocusNode> _nodes = {};
  String _typed = '';
  Timer? _pause;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _goTo(widget.entries.indexWhere((entry) => entry.isCurrent));
    });
  }

  @override
  void dispose() {
    _pause?.cancel();
    for (final node in _nodes.values) {
      node.dispose();
    }
    super.dispose();
  }

  void _goTo(int index) {
    final node = _nodes[index];
    if (node == null) return;
    node.requestFocus();
    unawaited(Scrollable.ensureVisible(node.context!, alignment: 0.5));
  }

  KeyEventResult _onKey(FocusNode _, KeyEvent event) {
    final letter = event.character ?? '';
    if (event is! KeyDownEvent || !_letter.hasMatch(letter)) return KeyEventResult.ignored;
    _typed += letter.toLowerCase();
    _pause?.cancel();
    _pause = Timer(_typingPause, () => _typed = '');
    _goTo(widget.entries.indexWhere((entry) => entry.label.toLowerCase().startsWith(_typed)));
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final hasCurrent = widget.entries.any((entry) => entry.isCurrent);
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onKeyEvent: _onKey,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (index, entry) in widget.entries.indexed) ...[
              if (entry.startsGroup) const MenuRule(),
              _MenuRow(
                entry,
                hasMark: hasCurrent,
                focusNode: _nodes[index] ??= FocusNode(debugLabel: entry.label),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

final class MenuRule extends StatelessWidget {
  const MenuRule({super.key});

  @override
  Widget build(BuildContext context) => Container(
    height: 1,
    margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
    color: Look.of(context).rule,
  );
}

final class _MenuRow extends StatelessWidget {
  const _MenuRow(this.entry, {required this.hasMark, required this.focusNode});

  final MenuEntry entry;
  final bool hasMark;
  final FocusNode focusNode;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    final isEnabled = entry.onSelected != null;
    final ink = isEnabled ? look.ink : look.inkFaint;
    final detail = entry.detail;
    final glyph = entry.glyph;
    return Pressable(
      onPressed: entry.onSelected,
      label: detail == null ? entry.label : '${entry.label}, $detail',
      isSelected: entry.isCurrent,
      focusNode: focusNode,
      onFocused: entry.onFocused,
      hasFocusRing: false,
      builder: (context, {required isHovered}) => Container(
        constraints: const BoxConstraints(minHeight: 30),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: isHovered ? look.hover : null,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          spacing: 8,
          children: [
            if (hasMark)
              Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(
                  color: entry.isCurrent ? look.gold : null,
                  shape: BoxShape.circle,
                ),
              ),
            if (glyph != null) ObelusIcon(glyph, color: look.inkSoft),
            Expanded(
              child: Text(
                entry.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Type.body.copyWith(
                  color: ink,
                  fontWeight: entry.isCurrent ? Type.semibold : null,
                ),
              ),
            ),
            if (detail != null)
              Text(
                detail,
                style: Type.small.copyWith(
                  color: isEnabled ? look.inkSoft : ink,
                  fontFeatures: Type.numbers,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
