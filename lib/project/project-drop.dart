import 'dart:io';

import 'package:desktop_drop/desktop_drop.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../language/generated/copy.dart';
import '../shared/icon.dart';
import '../theme/look.dart';
import '../theme/type.dart';
import 'project-provider.dart';

final class ProjectDrop extends ConsumerStatefulWidget {
  const ProjectDrop({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<ProjectDrop> createState() => _ProjectDropState();
}

final class _ProjectDropState extends ConsumerState<ProjectDrop> {
  bool _isOver = false;

  void _setOver({required bool isOver}) => setState(() => _isOver = isOver);

  Future<void> _open(DropDoneDetails dropped) async {
    final path = dropped.files.firstOrNull?.path;
    if (path == null) return;
    final folder = FileSystemEntity.isDirectorySync(path) ? path : File(path).parent.path;
    await ref.read(projectOpenerProvider.notifier).open(folder);
  }

  @override
  Widget build(BuildContext context) => DropTarget(
    onDragEntered: (_) => _setOver(isOver: true),
    onDragExited: (_) => _setOver(isOver: false),
    onDragDone: _open,
    child: Stack(
      fit: StackFit.expand,
      children: [
        widget.child,
        if (_isOver) const IgnorePointer(child: _DropHint()),
      ],
    ),
  );
}

final class _DropHint extends StatelessWidget {
  const _DropHint();

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    return ColoredBox(
      color: Look.scrim,
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 22),
          decoration: BoxDecoration(
            color: look.raised,
            border: Border.all(color: look.edge),
            borderRadius: BorderRadius.circular(14),
            boxShadow: look.raisedShadow,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 12,
            children: [
              ObelusIcon(Glyph.folder, size: 24, color: look.ink),
              Text(Copy.of(context).projectDrop, style: Type.heading.copyWith(color: look.ink)),
            ],
          ),
        ),
      ),
    );
  }
}
