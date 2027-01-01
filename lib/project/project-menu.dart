import 'dart:async';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:obelus_core/obelus_core.dart';

import '../language/generated/copy.dart';
import '../setting/setting-opener.dart';
import '../shared/button.dart';
import '../shared/confirm-dialog.dart';
import '../shared/dropdown.dart';
import '../shared/icon.dart';
import '../shared/menu-list.dart';
import '../shared/pressable.dart';
import '../shared/shortcut-label.dart';
import '../theme/look.dart';
import '../theme/type.dart';
import 'project-provider.dart';

Future<void> pickProject(WidgetRef ref) async {
  final folder = await getDirectoryPath();
  if (folder != null) await ref.read(projectOpenerProvider.notifier).open(folder);
}

final class ProjectMenu extends ConsumerWidget {
  const ProjectMenu({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final look = Look.of(context);
    final copy = Copy.of(context);
    final currentId = ref.watch(currentProjectProvider);
    final projects = ref.watch(projectsProvider);
    final current = projects.where((project) => project.id == currentId).firstOrNull;
    return Dropdown(
      anchorBuilder: (context, toggle, {required isOpen}) => Pressable(
        onPressed: toggle,
        tooltip: isOpen ? null : copy.projectMenu,
        label: current?.name ?? copy.projectNone,
        isExpanded: isOpen,
        radius: 10,
        builder: (context, {required isHovered}) => Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: isHovered || isOpen ? look.hover : null,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            spacing: 12,
            children: [
              const ObelusMark(),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(copy.appName, style: Type.small.copyWith(color: look.inkSoft)),
                    Text(
                      current?.name ?? copy.projectNone,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Type.body.copyWith(
                        color: look.ink,
                        fontSize: 15,
                        fontWeight: Type.semibold,
                      ),
                    ),
                  ],
                ),
              ),
              ObelusIcon(Glyph.chevronDown, color: look.inkFaint),
            ],
          ),
        ),
      ),
      menuBuilder: (context, close) => SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final project in projects)
              _ProjectRow(
                project: project,
                isCurrent: project.id == currentId,
                onOpened: () {
                  close();
                  ref.read(currentProjectProvider.notifier).show(project.id);
                },
              ),
            MenuList(
              entries: [
                MenuEntry(
                  label: copy.projectOpen,
                  detail: shortcutLabel('O'),
                  glyph: Glyph.folder,
                  onSelected: () {
                    close();
                    pickProject(ref);
                  },
                ),
                MenuEntry(
                  label: copy.settingOpen,
                  detail: shortcutLabel(','),
                  glyph: Glyph.settings,
                  onSelected: () {
                    close();
                    unawaited(openSettings(context, ref));
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

final class _ProjectRow extends ConsumerWidget {
  const _ProjectRow({required this.project, required this.isCurrent, required this.onOpened});

  final ProjectInfo project;
  final bool isCurrent;
  final VoidCallback onOpened;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final copy = Copy.of(context);
    final isGone = !isProject(project.root);
    return Row(
      children: [
        Expanded(
          child: MenuList(
            entries: [
              MenuEntry(
                label: project.name,
                detail: isGone ? copy.projectGone : null,
                isCurrent: isCurrent,
                onSelected: isGone ? null : onOpened,
              ),
            ],
          ),
        ),
        IconAction(
          glyph: Glyph.close,
          size: 28,
          tooltip: copy.projectRemove,
          onPressed: () async {
            final isConfirmed = await confirm(
              context,
              Confirmation(
                question: copy.projectConfirmRemove(project.name),
                consequence: copy.projectConfirmRemoveText,
                action: copy.projectRemove,
                cancel: copy.cancel,
              ),
            );
            if (isConfirmed) {
              await ref.read(currentProjectProvider.notifier).forget(project.id);
            }
          },
        ),
      ],
    );
  }
}
