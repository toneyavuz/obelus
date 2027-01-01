import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show Tooltip;

import '../theme/look.dart';

typedef PressableBuilder = Widget Function(BuildContext context, {required bool isHovered});

final class Pressable extends StatefulWidget {
  const Pressable({
    required this.onPressed,
    required this.builder,
    this.label,
    this.tooltip,
    this.isSelected,
    this.isExpanded,
    this.radius = 8,
    this.hasAutofocus = false,
    this.focusNode,
    this.onFocused,
    this.hasFocusRing = true,
    super.key,
  });

  final VoidCallback? onPressed;
  final PressableBuilder builder;
  final String? label;
  final String? tooltip;
  final bool? isSelected;
  final bool? isExpanded;
  final double radius;
  final bool hasAutofocus;
  final FocusNode? focusNode;
  final VoidCallback? onFocused;
  final bool hasFocusRing;

  @override
  State<Pressable> createState() => _PressableState();
}

final class _PressableState extends State<Pressable> {
  bool _isHovered = false;
  bool _isReached = false;

  bool get _isEnabled => widget.onPressed != null;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    final content = Semantics(
      button: true,
      enabled: _isEnabled,
      label: widget.label ?? widget.tooltip,
      selected: widget.isSelected,
      expanded: widget.isExpanded,
      onTap: widget.onPressed,
      child: FocusableActionDetector(
        enabled: _isEnabled,
        autofocus: widget.hasAutofocus,
        focusNode: widget.focusNode,
        onFocusChange: (hasFocus) {
          if (hasFocus) widget.onFocused?.call();
        },
        mouseCursor: _isEnabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
        onShowHoverHighlight: (isHovered) => setState(() => _isHovered = isHovered),
        onShowFocusHighlight: (isReached) => setState(() => _isReached = isReached),
        shortcuts: const {
          SingleActivator(LogicalKeyboardKey.enter): ActivateIntent(),
          SingleActivator(LogicalKeyboardKey.space): ActivateIntent(),
        },
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              widget.onPressed?.call();
              return null;
            },
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          onTap: widget.onPressed,
          child: DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(widget.radius + 2),
              border: _isReached && widget.hasFocusRing
                  ? Border.all(
                      color: look.ink,
                      width: 2,
                      strokeAlign: BorderSide.strokeAlignOutside,
                    )
                  : null,
            ),
            child: widget.builder(
              context,
              isHovered: _isEnabled && (_isHovered || (_isReached && !widget.hasFocusRing)),
            ),
          ),
        ),
      ),
    );
    final tooltip = widget.tooltip;
    return tooltip == null
        ? content
        : Tooltip(
            message: tooltip,
            excludeFromSemantics: true,
            waitDuration: const Duration(milliseconds: 500),
            child: content,
          );
  }
}
