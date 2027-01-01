import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart' show Tooltip;
import 'package:obelus_core/obelus_core.dart';

import '../app/command.dart';
import '../language/generated/copy.dart';
import '../map/map-text.dart';
import '../shared/file-icon.dart';
import '../shared/pressable.dart';
import '../theme/file-icon-theme.dart';
import '../theme/look.dart';
import '../theme/type.dart';
import '../walk/walk.dart';
import 'crumb.dart';

const _gap = 6.0;
const _iconRoom = fileIconSize + _gap;
const _padding = 6.0;
final _style = Type.body.copyWith(fontSize: 14, height: 20 / 14);

typedef _Crumb = ({String name, String? hint, VoidCallback? onPressed});

final class CrumbLine extends ConsumerWidget {
  const CrumbLine({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final copy = Copy.of(context);
    final commands = ref.read(commandsProvider);
    final room = ref.watch(roomProvider.select((state) => state.room));
    final (:folders, :file) = ref.watch(crumbsProvider);
    final page = switch (room) {
      Room.notes => copy.stageNotes,
      Room.talk => copy.stageConversation,
      Room.code when file == null => copy.stageCode,
      Room.code || Room.map => null,
    };
    if (page != null) return _Line([(name: page, hint: null, onPressed: null)], picture: null);
    final isWhole = folders.isEmpty && file == null;
    final last = file ?? folders.lastOrNull;
    return _Line([
      (
        name: copy.stageMap,
        hint: null,
        onPressed: isWhole ? null : () => commands.openMapAt(const []),
      ),
      for (final (index, folder) in folders.indexed)
        (
          name: folder == rootArea
              ? copy.fileRootFolder
              : index == 0
              ? folder
              : nameWithin(folders[index - 1], folder),
          hint: folder,
          onPressed: folder == last
              ? null
              : () => commands.openMapAt(folders.sublist(0, index + 1)),
        ),
      if (file != null) (name: file.split('/').last, hint: file, onPressed: null),
    ], picture: file == null ? null : filePictureOf(context, file));
  }
}

final class _Line extends StatelessWidget {
  const _Line(this.crumbs, {required this.picture});

  final List<_Crumb> crumbs;
  final FilePicture? picture;

  double _widthOf(_Crumb crumb) =>
      widthOf(
        TextSpan(
          text: crumb.name,
          style: _style.copyWith(fontWeight: Type.medium),
        ),
      ) +
      2 * _padding +
      1;

  List<_Crumb> _fitting(double room) {
    final slash = widthOf(TextSpan(text: '/', style: _style));
    double widthOfAll(List<_Crumb> crumbs) =>
        crumbs.map(_widthOf).fold(picture == null ? 0.0 : _iconRoom, (sum, width) => sum + width) +
        (crumbs.length - 1) * slash;
    for (var left = 0; left < crumbs.length - 1; left++) {
      final shown = left == 0
          ? crumbs
          : [
              crumbs.first,
              (name: '…', hint: crumbs[left].hint, onPressed: crumbs[left].onPressed),
              ...crumbs.skip(left + 1),
            ];
      if (widthOfAll(shown) <= room) return shown;
    }
    return crumbs.length <= 2
        ? crumbs
        : [
            (
              name: '…',
              hint: crumbs[crumbs.length - 2].hint,
              onPressed: crumbs[crumbs.length - 2].onPressed,
            ),
            crumbs.last,
          ];
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final shown = _fitting(constraints.maxWidth);
      final look = Look.of(context);
      return Row(
        children: [
          for (final crumb in shown.take(shown.length - 1)) ...[
            _Step(crumb),
            Text('/', style: _style.copyWith(color: look.inkFaint)),
          ],
          if (picture case final picture?)
            Padding(
              padding: const EdgeInsetsDirectional.only(start: _gap),
              child: FileIcon(picture),
            ),
          Flexible(child: _Step(shown.last)),
        ],
      );
    },
  );
}

final class _Step extends StatelessWidget {
  const _Step(this.crumb);

  final _Crumb crumb;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    final (:name, :hint, :onPressed) = crumb;
    if (onPressed != null) {
      return Pressable(
        onPressed: onPressed,
        label: name,
        tooltip: hint,
        radius: 5,
        builder: (context, {required isHovered}) => Container(
          padding: const EdgeInsets.symmetric(horizontal: _padding, vertical: 4),
          decoration: BoxDecoration(
            color: isHovered ? look.hover : null,
            borderRadius: BorderRadius.circular(5),
          ),
          child: Text(name, style: _style.copyWith(color: isHovered ? look.ink : look.inkSoft)),
        ),
      );
    }
    final text = Padding(
      padding: const EdgeInsets.symmetric(horizontal: _padding, vertical: 4),
      child: Text(
        name,
        textDirection: TextDirection.ltr,
        maxLines: 1,
        softWrap: false,
        overflow: TextOverflow.ellipsis,
        style: _style.copyWith(color: look.ink, fontWeight: Type.medium),
      ),
    );
    return hint == null ? text : Tooltip(message: hint, child: text);
  }
}
