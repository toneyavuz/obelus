import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../companion/assistant-provider.dart';
import '../language/generated/copy.dart';
import '../project/project-menu.dart';
import '../project/project-provider.dart';
import '../setting/setting-opener.dart';
import '../stage/ask-line.dart';
import '../walk/walk.dart';
import '../shared/platform.dart';
import 'command.dart';

final class AppMenu extends ConsumerWidget {
  const AppMenu({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!isMac) return child;
    final copy = Copy.of(context);
    final commands = ref.read(commandsProvider);
    final projects = ref.watch(projectsProvider);
    PlatformMenuItem command(String label, VoidCallback act, [SingleActivator? shortcut]) =>
        PlatformMenuItem(
          label: label,
          onSelected: () {
            if (ModalRoute.isCurrentOf(context) ?? true) act();
          },
          shortcut: shortcut,
        );
    PlatformMenuItemGroup system(List<PlatformProvidedMenuItemType> types) => PlatformMenuItemGroup(
      members: [for (final type in types) PlatformProvidedMenuItem(type: type)],
    );
    return PlatformMenuBar(
      menus: [
        PlatformMenu(
          label: copy.appName,
          menus: [
            system([PlatformProvidedMenuItemType.about]),
            PlatformMenuItemGroup(
              members: [
                command(
                  copy.settingOpen,
                  () => unawaited(openSettings(context, ref)),
                  const SingleActivator(LogicalKeyboardKey.comma, meta: true),
                ),
              ],
            ),
            system([PlatformProvidedMenuItemType.servicesSubmenu]),
            system([
              PlatformProvidedMenuItemType.hide,
              PlatformProvidedMenuItemType.hideOtherApplications,
              PlatformProvidedMenuItemType.showAllApplications,
            ]),
            system([PlatformProvidedMenuItemType.quit]),
          ],
        ),
        PlatformMenu(
          label: copy.menuFile,
          menus: [
            command(
              copy.projectOpen,
              () => pickProject(ref),
              const SingleActivator(LogicalKeyboardKey.keyO, meta: true),
            ),
            PlatformMenu(
              label: copy.projectOpenRecent,
              menus: [
                for (final project in projects)
                  command(
                    project.name,
                    () => ref.read(currentProjectProvider.notifier).show(project.id),
                  ),
              ],
            ),
          ],
        ),
        PlatformMenu(
          label: copy.menuEdit,
          menus: [
            PlatformMenuItemGroup(
              members: [
                command(
                  copy.menuUndo,
                  () => _onFocus(const UndoTextIntent(SelectionChangedCause.keyboard)),
                  const SingleActivator(LogicalKeyboardKey.keyZ, meta: true),
                ),
                command(
                  copy.menuRedo,
                  () => _onFocus(const RedoTextIntent(SelectionChangedCause.keyboard)),
                  const SingleActivator(LogicalKeyboardKey.keyZ, meta: true, shift: true),
                ),
              ],
            ),
            PlatformMenuItemGroup(
              members: [
                command(
                  copy.menuCut,
                  () => _onFocus(const CopySelectionTextIntent.cut(SelectionChangedCause.keyboard)),
                  const SingleActivator(LogicalKeyboardKey.keyX, meta: true),
                ),
                command(
                  copy.menuCopy,
                  () => _onFocus(CopySelectionTextIntent.copy),
                  const SingleActivator(LogicalKeyboardKey.keyC, meta: true),
                ),
                command(
                  copy.menuPaste,
                  () => _onFocus(const PasteTextIntent(SelectionChangedCause.keyboard)),
                  const SingleActivator(LogicalKeyboardKey.keyV, meta: true),
                ),
                command(
                  copy.menuSelectAll,
                  () => _onFocus(const SelectAllTextIntent(SelectionChangedCause.keyboard)),
                  const SingleActivator(LogicalKeyboardKey.keyA, meta: true),
                ),
              ],
            ),
          ],
        ),
        PlatformMenu(
          label: copy.menuView,
          menus: [
            PlatformMenuItemGroup(
              members: [
                for (final (room, label, key) in [
                  (Room.code, copy.stageCode, LogicalKeyboardKey.digit1),
                  (Room.map, copy.stageMap, LogicalKeyboardKey.digit2),
                  (Room.notes, copy.stageNotes, LogicalKeyboardKey.digit3),
                  (Room.talk, copy.stageConversation, LogicalKeyboardKey.digit4),
                ])
                  command(label, () => commands.enter(room), SingleActivator(key, meta: true)),
              ],
            ),
            PlatformMenuItemGroup(
              members: [
                command(
                  copy.menuResetFont,
                  commands.resetFontSize,
                  const SingleActivator(LogicalKeyboardKey.digit0, meta: true),
                ),
                command(
                  copy.menuLargerFont,
                  () => commands.resizeFont(1),
                  const SingleActivator(LogicalKeyboardKey.equal, meta: true),
                ),
                command(
                  copy.menuSmallerFont,
                  () => commands.resizeFont(-1),
                  const SingleActivator(LogicalKeyboardKey.minus, meta: true),
                ),
              ],
            ),
            system([PlatformProvidedMenuItemType.toggleFullScreen]),
          ],
        ),
        PlatformMenu(
          label: copy.stageConversation,
          menus: [
            command(
              copy.stageTalk(ref.watch(assistantProvider).label),
              () => toggleTalk(context, ref),
            ),
            command(copy.stageWrite, commands.ask),
            command(
              copy.approve,
              commands.approve,
              const SingleActivator(LogicalKeyboardKey.enter, meta: true),
            ),
            PlatformMenuItemGroup(
              members: [
                command(
                  copy.menuBack,
                  commands.goBack,
                  const SingleActivator(LogicalKeyboardKey.bracketLeft, meta: true),
                ),
                command(
                  copy.menuForward,
                  commands.goForward,
                  const SingleActivator(LogicalKeyboardKey.bracketRight, meta: true),
                ),
              ],
            ),
          ],
        ),
        PlatformMenu(
          label: copy.menuWindow,
          menus: [
            system([
              PlatformProvidedMenuItemType.minimizeWindow,
              PlatformProvidedMenuItemType.zoomWindow,
            ]),
            system([PlatformProvidedMenuItemType.arrangeWindowsInFront]),
          ],
        ),
      ],
      child: child,
    );
  }

  static void _onFocus(Intent intent) {
    final context = FocusManager.instance.primaryFocus?.context;
    if (context != null) Actions.maybeInvoke(context, intent);
  }
}
