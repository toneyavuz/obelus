import 'package:flutter/widgets.dart';

import 'code-font.dart';
import 'file-icon-theme.dart';
import 'look.dart';

final class LookScope extends InheritedWidget {
  const LookScope({
    required this.look,
    required super.child,
    this.codeFont = const CodeFont(),
    this.fileIcons,
    super.key,
  });

  final Look look;
  final CodeFont codeFont;
  final FileIconTheme? fileIcons;

  static LookScope of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<LookScope>()!;

  @override
  bool updateShouldNotify(LookScope oldWidget) =>
      oldWidget.look != look || oldWidget.codeFont != codeFont || oldWidget.fileIcons != fileIcons;
}
