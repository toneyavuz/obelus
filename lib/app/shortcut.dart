import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../project/project-menu.dart';
import '../reading/reading.dart';
import '../setting/setting-opener.dart';
import '../shared/dropdown.dart';
import '../shared/platform.dart';
import '../stage/ask-line.dart';
import '../walk/walk.dart';
import 'command.dart';

typedef _Act = void Function(AppCommands commands);

final class AppShortcuts extends ConsumerStatefulWidget {
  const AppShortcuts({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<AppShortcuts> createState() => _AppShortcutsState();
}

final class _AppShortcutsState extends ConsumerState<AppShortcuts> {
  static final _readingKeys = <ShortcutActivator, _Act>{
    const SingleActivator(LogicalKeyboardKey.enter): (commands) => commands.ask(),
    const SingleActivator(LogicalKeyboardKey.escape): (commands) => commands.stopTalk(),
    const SingleActivator(LogicalKeyboardKey.arrowUp): (commands) =>
        commands.scroll(ScrollStep.lineUp),
    const SingleActivator(LogicalKeyboardKey.arrowDown): (commands) =>
        commands.scroll(ScrollStep.lineDown),
    const SingleActivator(LogicalKeyboardKey.pageUp): (commands) =>
        commands.scroll(ScrollStep.pageUp),
    const SingleActivator(LogicalKeyboardKey.pageDown): (commands) =>
        commands.scroll(ScrollStep.pageDown),
    const SingleActivator(LogicalKeyboardKey.f7): (commands) =>
        commands.scroll(ScrollStep.nextChange),
    const SingleActivator(LogicalKeyboardKey.f7, shift: true): (commands) =>
        commands.scroll(ScrollStep.previousChange),
    const SingleActivator(LogicalKeyboardKey.keyJ): (commands) => commands.hearSentenceBefore(),
    const SingleActivator(LogicalKeyboardKey.keyK): (commands) => commands.pauseOrResume(),
    const SingleActivator(LogicalKeyboardKey.keyL): (commands) => commands.hearSentenceAfter(),
    const SingleActivator(LogicalKeyboardKey.home): (commands) => commands.scroll(ScrollStep.start),
    const SingleActivator(LogicalKeyboardKey.end): (commands) => commands.scroll(ScrollStep.end),
  };

  static final _travelKeys = <ShortcutActivator, _Act>{
    const SingleActivator(LogicalKeyboardKey.arrowLeft): (commands) => commands.goBack(),
    const SingleActivator(LogicalKeyboardKey.arrowRight): (commands) => commands.goForward(),
  };

  static final _travelKeysFromTheRight = <ShortcutActivator, _Act>{
    const SingleActivator(LogicalKeyboardKey.arrowRight): (commands) => commands.goBack(),
    const SingleActivator(LogicalKeyboardKey.arrowLeft): (commands) => commands.goForward(),
  };

  static final _controlKeys = <ShortcutActivator, _Act>{
    const SingleActivator(LogicalKeyboardKey.arrowLeft, alt: true): (commands) => commands.goBack(),
    const SingleActivator(LogicalKeyboardKey.arrowRight, alt: true): (commands) =>
        commands.goForward(),
    const SingleActivator(LogicalKeyboardKey.digit1, control: true): (commands) =>
        commands.enter(Room.code),
    const SingleActivator(LogicalKeyboardKey.digit2, control: true): (commands) =>
        commands.enter(Room.map),
    const SingleActivator(LogicalKeyboardKey.digit3, control: true): (commands) =>
        commands.enter(Room.notes),
    const SingleActivator(LogicalKeyboardKey.digit4, control: true): (commands) =>
        commands.enter(Room.talk),
    const SingleActivator(LogicalKeyboardKey.enter, control: true): (commands) =>
        commands.approve(),
    const SingleActivator(LogicalKeyboardKey.equal, control: true): (commands) =>
        commands.resizeFont(1),
    const SingleActivator(LogicalKeyboardKey.minus, control: true): (commands) =>
        commands.resizeFont(-1),
    const SingleActivator(LogicalKeyboardKey.digit0, control: true): (commands) =>
        commands.resetFontSize(),
  };

  static const _talkKey = SingleActivator(LogicalKeyboardKey.space, includeRepeats: false);
  static const _openKey = SingleActivator(LogicalKeyboardKey.keyO, control: true);
  static const _settingsKey = SingleActivator(LogicalKeyboardKey.comma, control: true);

  @override
  void initState() {
    super.initState();
    FocusManager.instance.addLateKeyEventHandler(_onKey);
  }

  @override
  void dispose() {
    FocusManager.instance.removeLateKeyEventHandler(_onKey);
    super.dispose();
  }

  bool get _isInFieldOrMenu {
    final focused = FocusManager.instance.primaryFocus?.context;
    return focused?.findAncestorWidgetOfExactType<EditableText>() != null ||
        focused?.findAncestorWidgetOfExactType<DropdownPanel>() != null;
  }

  KeyEventResult _onKey(KeyEvent event) {
    if (!(ModalRoute.isCurrentOf(context) ?? true)) return KeyEventResult.ignored;
    bool isPressed(ShortcutActivator keys) => keys.accepts(event, HardwareKeyboard.instance);
    if (!_isInFieldOrMenu && isPressed(_talkKey)) {
      toggleTalk(context, ref);
      return KeyEventResult.handled;
    }
    if (!isMac && isPressed(_openKey)) {
      unawaited(pickProject(ref));
      return KeyEventResult.handled;
    }
    if (!isMac && isPressed(_settingsKey)) {
      unawaited(openSettings(context, ref));
      return KeyEventResult.handled;
    }
    final keys = {
      if (!_isInFieldOrMenu) ...{
        ..._readingKeys,
        ...Directionality.of(context) == TextDirection.ltr ? _travelKeys : _travelKeysFromTheRight,
      },
      if (!isMac) ..._controlKeys,
    };
    final act = keys.entries.where((entry) => isPressed(entry.key)).firstOrNull?.value;
    if (act == null) return KeyEventResult.ignored;
    act(ref.read(commandsProvider));
    return KeyEventResult.handled;
  }

  void _onPointer(PointerDownEvent event) {
    if (event.buttons & kBackMouseButton != 0) ref.read(commandsProvider).goBack();
    if (event.buttons & kForwardMouseButton != 0) ref.read(commandsProvider).goForward();
  }

  @override
  Widget build(BuildContext context) => Listener(onPointerDown: _onPointer, child: widget.child);
}
