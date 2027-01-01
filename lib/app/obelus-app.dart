import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:obelus_core/obelus_core.dart' show FailureCode;

import '../language/generated/copy.dart';
import '../language/language-provider.dart';
import '../project/project-drop.dart';
import '../project/project-menu.dart';
import '../project/project-provider.dart';
import '../reading/reading.dart';
import '../setting/setting-store.dart';
import '../setting/setting-window.dart';
import '../shared/button.dart';
import '../shared/confirm-dialog.dart';
import '../shared/icon.dart';
import '../shared/platform.dart';
import '../theme/look.dart';
import '../theme/looks-provider.dart';
import '../stage/stage.dart';
import '../theme/type.dart';
import '../voice/voice-session.dart';
import 'app-frame.dart';
import 'app-menu.dart';
import 'shortcut.dart';
import 'status-menu.dart';
import 'window-look.dart';

final class ObelusApp extends ConsumerWidget {
  const ObelusApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => AppFrame(
    looks: ref.watch(looksProvider),
    settings: ref.watch(settingsProvider),
    language: ref.watch(languageProvider),
    home: const WindowLook(
      child: AppMenu(
        child: StatusMenu(
          child: AppShortcuts(child: ProjectDrop(child: _Window())),
        ),
      ),
    ),
  );
}

final class _Window extends ConsumerWidget {
  const _Window();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final copy = Copy.of(context);
    final project = ref.watch(currentProjectProvider);
    final desk = ref.watch(deskProvider);
    if (isMac) ref.watch(settingWindowProvider);
    ref
      ..watch(readingProvider)
      ..watch(voiceSessionProvider)
      ..listen(projectOpenerProvider, (_, failure) {
        if (failure != null) unawaited(_explain(context, ref, failure));
      });
    if (project == null) return const _Welcome();
    if (desk.hasError) return _Message(copy.projectFailed);
    if (desk.value?.project.id != project) return _Message(copy.projectOpening);
    return const Stage();
  }
}

Future<void> _explain(BuildContext context, WidgetRef ref, FailureCode failure) async {
  final copy = Copy.of(context);
  final (title, text) = switch (failure) {
    FailureCode.gitMissing => (copy.projectGitMissing, copy.projectGitMissingText),
    _ => (copy.projectNotOpened, copy.projectNotOpenedText),
  };
  await inform(context, title: title, text: text, close: copy.close);
  ref.read(projectOpenerProvider.notifier).forgive();
}

final class _Message extends StatelessWidget {
  const _Message(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: Look.of(context).room,
    child: Center(
      child: Text(text, style: Type.body.copyWith(color: Look.of(context).inkSoft)),
    ),
  );
}

final class _Welcome extends ConsumerWidget {
  const _Welcome();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final look = Look.of(context);
    final copy = Copy.of(context);
    return ColoredBox(
      color: Look.of(context).room,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 14,
          children: [
            const ObelusMark(size: 72),
            Text(
              copy.projectEmptyTitle,
              style: Type.body.copyWith(
                color: look.ink,
                fontSize: 24,
                height: 32 / 24,
                fontWeight: Type.semibold,
              ),
            ),
            Text(copy.projectEmptyText, style: Type.body.copyWith(color: look.inkSoft)),
            ObelusButton(
              label: copy.projectOpen,
              look: ButtonLook.primary,
              isLarge: true,
              onPressed: () => pickProject(ref),
            ),
          ],
        ),
      ),
    );
  }
}
