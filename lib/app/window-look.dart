import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:window_manager/window_manager.dart';

import '../language/generated/copy.dart';
import '../setting/setting-window.dart';
import '../shared/platform.dart';
import '../theme/look.dart';

final class WindowLook extends ConsumerStatefulWidget {
  const WindowLook({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<WindowLook> createState() => _WindowLookState();
}

final class _WindowLookState extends ConsumerState<WindowLook> {
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final look = Look.of(context);
    unawaited(windowManager.setBrightness(look.isDark ? Brightness.dark : Brightness.light));
    if (isMac) {
      final settings = ref.read(settingWindowProvider);
      unawaited(settings.dress(title: Copy.of(context).settingTitle, look: look));
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
