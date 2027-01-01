import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../theme/look.dart';

final class Dropdown extends StatefulWidget {
  const Dropdown({
    required this.anchorBuilder,
    required this.menuBuilder,
    this.minWidth = 296,
    this.opensUp = false,
    this.alignsEnd = false,
    this.onOpened,
    this.onClosed,
    super.key,
  });

  final Widget Function(BuildContext context, VoidCallback toggle, {required bool isOpen})
  anchorBuilder;
  final Widget Function(BuildContext context, VoidCallback close) menuBuilder;
  final double minWidth;
  final bool opensUp;
  final bool alignsEnd;
  final VoidCallback? onOpened;
  final VoidCallback? onClosed;

  @override
  State<Dropdown> createState() => _DropdownState();
}

final class _DropdownState extends State<Dropdown> {
  final _portal = OverlayPortalController();
  final _link = LayerLink();
  final _focus = FocusScopeNode(debugLabel: 'dropdown');
  FocusNode? _previousFocus;

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  void _toggle() => _portal.isShowing ? _close() : _open();

  void _open() {
    _previousFocus = FocusManager.instance.primaryFocus;
    setState(_portal.show);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_portal.isShowing) _focus.requestFocus();
    });
    widget.onOpened?.call();
  }

  void _close() {
    if (!_portal.isShowing) return;
    setState(_portal.hide);
    _previousFocus?.requestFocus();
    widget.onClosed?.call();
  }

  @override
  Widget build(BuildContext context) => TapRegion(
    groupId: this,
    onTapOutside: (_) => _close(),
    child: CompositedTransformTarget(
      link: _link,
      child: OverlayPortal(
        controller: _portal,
        overlayChildBuilder: _buildMenu,
        child: widget.anchorBuilder(context, _toggle, isOpen: _portal.isShowing),
      ),
    ),
  );

  Widget _buildMenu(BuildContext overlayContext) {
    final anchor = context.findRenderObject()! as RenderBox;
    final place = anchor.localToGlobal(Offset.zero);
    final below = MediaQuery.sizeOf(context).height - place.dy - anchor.size.height;
    final room = (widget.opensUp ? place.dy : below) - 16;
    final side = widget.opensUp || widget.alignsEnd ? 1.0 : -1.0;
    return Align(
      alignment: Alignment.topLeft,
      child: CompositedTransformFollower(
        link: _link,
        targetAnchor: AlignmentDirectional(
          side,
          widget.opensUp ? -1 : 1,
        ).resolve(Directionality.of(context)),
        followerAnchor: AlignmentDirectional(
          side,
          widget.opensUp ? 1 : -1,
        ).resolve(Directionality.of(context)),
        offset: Offset(0, widget.opensUp ? -4 : 4),
        child: TapRegion(
          groupId: this,
          child: CallbackShortcuts(
            bindings: {
              const SingleActivator(LogicalKeyboardKey.escape): _close,
              const SingleActivator(LogicalKeyboardKey.arrowDown): _focus.nextFocus,
              const SingleActivator(LogicalKeyboardKey.arrowUp): _focus.previousFocus,
            },
            child: FocusScope(
              node: _focus,
              child: DropdownPanel(
                constraints: BoxConstraints(
                  minWidth: widget.minWidth,
                  maxWidth: max(widget.minWidth, anchor.size.width),
                  maxHeight: room,
                ),
                child: widget.menuBuilder(context, _close),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

final class DropdownPanel extends StatelessWidget {
  const DropdownPanel({required this.constraints, required this.child, super.key});

  final BoxConstraints constraints;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    return Container(
      constraints: constraints,
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: look.raised,
        border: Border.all(color: look.edge),
        borderRadius: BorderRadius.circular(12),
        boxShadow: look.raisedShadow,
      ),
      child: child,
    );
  }
}
