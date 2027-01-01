import 'package:flutter/widgets.dart';

import '../theme/look-scope.dart';
import '../theme/look.dart';
import '../theme/type.dart';
import 'button.dart';

final class Confirmation {
  const Confirmation({
    required this.question,
    required this.consequence,
    required this.action,
    required this.cancel,
    this.isHarmless = false,
  });

  final String question;
  final String consequence;
  final String action;
  final String cancel;
  final bool isHarmless;
}

Future<bool> confirm(BuildContext context, Confirmation confirmation) async {
  final answer = await _ask(
    context,
    dismissal: confirmation.cancel,
    title: confirmation.question,
    text: confirmation.consequence,
    buttons: (close) => [
      ObelusButton(
        label: confirmation.cancel,
        isLarge: true,
        isDefault: !confirmation.isHarmless,
        onPressed: () => close(false),
      ),
      ObelusButton(
        label: confirmation.action,
        isLarge: true,
        isDefault: confirmation.isHarmless,
        look: confirmation.isHarmless ? ButtonLook.primary : ButtonLook.danger,
        onPressed: () => close(true),
      ),
    ],
  );
  return answer ?? false;
}

Future<void> inform(
  BuildContext context, {
  required String title,
  required String text,
  required String close,
}) => _ask(
  context,
  dismissal: close,
  title: title,
  text: text,
  buttons: (dismiss) => [
    ObelusButton(
      label: close,
      isLarge: true,
      isDefault: true,
      look: ButtonLook.primary,
      onPressed: () => dismiss(true),
    ),
  ],
);

Future<bool?> _ask(
  BuildContext context, {
  required String dismissal,
  required String title,
  required String text,
  required List<Widget> Function(ValueChanged<bool> close) buttons,
}) {
  final look = Look.of(context);
  return showGeneralDialog<bool>(
    context: context,
    barrierDismissible: true,
    barrierLabel: dismissal,
    barrierColor: Look.scrim,
    transitionDuration: const Duration(milliseconds: 120),
    transitionBuilder: (context, animation, _, child) =>
        FadeTransition(opacity: animation, child: child),
    pageBuilder: (context, _, _) => LookScope(
      look: look,
      child: _Dialog(
        title: title,
        text: text,
        buttons: buttons((answer) => Navigator.pop(context, answer)),
      ),
    ),
  );
}

final class _Dialog extends StatelessWidget {
  const _Dialog({required this.title, required this.text, required this.buttons});

  final String title;
  final String text;
  final List<Widget> buttons;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    return Center(
      child: Semantics(
        scopesRoute: true,
        namesRoute: true,
        explicitChildNodes: true,
        label: title,
        child: Container(
          width: 420,
          margin: const EdgeInsets.all(24),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: look.raised,
            border: Border.all(color: look.edge),
            borderRadius: BorderRadius.circular(14),
            boxShadow: look.raisedShadow,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 6,
            children: [
              Text(title, style: Type.heading.copyWith(color: look.ink)),
              Text(text, style: Type.body.copyWith(color: look.inkSoft)),
              Padding(
                padding: const EdgeInsets.only(top: 14),
                child: Row(mainAxisAlignment: MainAxisAlignment.end, spacing: 8, children: buttons),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
