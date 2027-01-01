import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../language/generated/copy.dart';
import '../shared/button.dart';
import '../shared/icon.dart';
import '../theme/look.dart';
import '../theme/type.dart';
import 'setting-desk.dart';
import 'setting-page.dart';

const _size = Size(760, 540);

Future<void> showSettingDialog(BuildContext context) => showGeneralDialog<void>(
  context: context,
  barrierDismissible: true,
  barrierLabel: Copy.of(context).close,
  barrierColor: Look.scrim,
  transitionDuration: const Duration(milliseconds: 120),
  transitionBuilder: (context, animation, _, child) =>
      FadeTransition(opacity: animation, child: child),
  pageBuilder: (context, _, _) => const _SettingDialog(),
);

final class _SettingDialog extends ConsumerWidget {
  const _SettingDialog();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final look = Look.of(context);
    final copy = Copy.of(context);
    return Center(
      child: Semantics(
        scopesRoute: true,
        namesRoute: true,
        explicitChildNodes: true,
        label: copy.settingTitle,
        child: Container(
          constraints: BoxConstraints.loose(_size),
          margin: const EdgeInsets.all(24),
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: look.room,
            border: Border.all(color: look.edge),
            borderRadius: BorderRadius.circular(10),
            boxShadow: look.raisedShadow,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsetsDirectional.fromSTEB(20, 4, 6, 4),
                decoration: BoxDecoration(
                  border: Border(bottom: BorderSide(color: look.rule)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        copy.settingTitle,
                        style: Type.body.copyWith(color: look.ink, fontWeight: Type.semibold),
                      ),
                    ),
                    IconAction(
                      glyph: Glyph.close,
                      tooltip: copy.close,
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: SettingPage(
                  view: ref.watch(settingViewProvider),
                  desk: ref.watch(settingDeskProvider),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
