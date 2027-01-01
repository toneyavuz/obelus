import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart' show NumberFormat;
import 'package:material_ui/material_ui.dart' show Tooltip;
import 'package:obelus_core/obelus_core.dart';

import '../language/generated/copy.dart';
import '../review/standing-look.dart';
import '../shared/file-icon.dart';
import '../shared/pressable.dart';
import '../theme/code-font.dart';
import '../theme/look.dart';
import '../theme/type.dart';
import 'board.dart';

const _nameHeight = 32.0;
const _lineHeight = 20.0;
const _pointedHeight = 28.0;
const _radius = 4.0;
const _padding = 8.0;
const _iconGap = 9.0;
const _barHeight = 3.0;
const _barStrength = 0.24;
const _shortestBar = 3.0;
const _columnGap = 36.0;
const _narrowest = 320.0;
const _widest = 460.0;
const _mostColumns = 4;
const _mostPointed = 3;
const _mostNamesInside = 10;

typedef StoryMark = ({String title, Color color});

final class BoardView extends StatelessWidget {
  const BoardView({
    required this.groups,
    required this.height,
    required this.captions,
    required this.standings,
    required this.pointed,
    required this.marksOf,
    required this.here,
    required this.hovered,
    required this.onFile,
    required this.onFolder,
    super.key,
  });

  final List<BoardGroup> groups;
  final double height;
  final Map<String, String> captions;
  final Map<String, Standing> standings;
  final Set<String> pointed;
  final Map<String, List<StoryMark>> marksOf;
  final String? here;
  final ValueNotifier<String?> hovered;
  final ValueChanged<String> onFile;
  final ValueChanged<String> onFolder;

  List<String> _pointedIn(ProjectPart part) {
    if (part.isFile || pointed.isEmpty) return const [];
    final inside = [
      for (final file in part.files)
        if (pointed.contains(file.path)) file.path,
    ];
    return inside.length == part.files.length ? const [] : inside.take(_mostPointed).toList();
  }

  bool _isLit(ProjectPart part) =>
      pointed.isNotEmpty && part.files.any((file) => pointed.contains(file.path));

  static double _rowHeightOf(BoardGroup group) => _nameHeight + (group.hasLines ? _lineHeight : 0);

  double _extraOf(BoardRow row) => _pointedIn(row.part).length * _pointedHeight;

  @override
  Widget build(BuildContext context) {
    final most = mostOf(groups);
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final columns = columnsOf(
          groups,
          height: height,
          most: ((width + _columnGap) / (_narrowest + _columnGap)).floor().clamp(1, _mostColumns),
          rowHeightOf: _rowHeightOf,
          extraOf: _extraOf,
        );
        final count = max(1, columns.length);
        final columnWidth = min(_widest, (width - (count - 1) * _columnGap) / count);
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: _columnGap,
          children: [
            for (final column in columns)
              SizedBox(
                width: columnWidth,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final (index, slice) in column.indexed) ...[
                      if (index > 0) const SizedBox(height: boardGroupGap),
                      _Heading(slice),
                      for (final row in slice.rows)
                        _Row(
                          row: row,
                          height: _rowHeightOf(slice.group),
                          hasLine: slice.group.hasLines,
                          captions: captions,
                          most: row.part.isFile ? most.lines : most.files,
                          standings: [for (final file in row.part.files) ?standings[file.path]],
                          isLit: _isLit(row.part),
                          pointed: _pointedIn(row.part),
                          marks: {for (final file in row.part.files) ...?marksOf[file.path]}
                              .toList(),
                          isHere: here != null && row.part.files.any((file) => file.path == here),
                          onHovered: ({required isHovered}) =>
                              hovered.value = isHovered ? row.part.path : null,
                          onPressed: () =>
                              row.part.isFile ? onFile(row.part.path) : onFolder(row.part.path),
                          onPointed: onFile,
                        ),
                    ],
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}

final class _Heading extends StatelessWidget {
  const _Heading(this.slice);

  final BoardSlice slice;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    final copy = Copy.of(context);
    final BoardGroup(:kind, :folder, :rows) = slice.group;
    final style = Type.body.copyWith(
      color: look.ink,
      fontSize: 15,
      height: 22 / 15,
      fontWeight: Type.semibold,
    );
    return Container(
      height: boardHeadingHeight,
      padding: const EdgeInsetsDirectional.fromSTEB(_padding, 0, _padding, 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Semantics(
              header: slice.isFirst,
              child: Text(
                slice.isFirst
                    ? switch (kind) {
                        GroupKind.area => folder!,
                        GroupKind.others => copy.mapOthers,
                        GroupKind.folders => copy.mapFolders,
                        GroupKind.files => copy.mapFiles,
                      }
                    : '',
                style: kind == GroupKind.area
                    ? style.copyWith(fontFamily: CodeFont.of(context).family)
                    : style,
              ),
            ),
          ),
          Text(
            rows.first.part.isFile ? copy.mapLineUnit : copy.mapFileUnit,
            style: Type.small.copyWith(color: look.inkSoft, height: 24 / 13),
          ),
        ],
      ),
    );
  }
}

final class _Row extends StatelessWidget {
  const _Row({
    required this.row,
    required this.height,
    required this.hasLine,
    required this.captions,
    required this.most,
    required this.standings,
    required this.isLit,
    required this.pointed,
    required this.marks,
    required this.isHere,
    required this.onHovered,
    required this.onPressed,
    required this.onPointed,
  });

  final BoardRow row;
  final double height;
  final bool hasLine;
  final Map<String, String> captions;
  final int most;
  final List<Standing> standings;
  final bool isLit;
  final List<String> pointed;
  final List<StoryMark> marks;
  final bool isHere;
  final void Function({required bool isHovered}) onHovered;
  final VoidCallback onPressed;
  final ValueChanged<String> onPointed;

  static String _nameOf(Copy copy, BoardRow row) => switch (row) {
    BoardRow(isOwnFiles: true) => copy.mapOwnFiles,
    BoardRow(name: rootArea) => copy.fileRootFolder,
    BoardRow(:final name) => name,
  };

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    final BoardRow(:part, :isOwnFiles) = row;
    final name = _nameOf(Copy.of(context), row);
    final caption = captions[part.path];
    final picture = filePictureOf(context, isOwnFiles ? '' : part.path, isFolder: !part.isFile);
    return MouseRegion(
      onEnter: (_) => onHovered(isHovered: true),
      onExit: (_) => onHovered(isHovered: false),
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: isLit
              ? look.band
              : isHere
              ? look.chip
              : null,
          borderRadius: BorderRadius.circular(_radius),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Pressable(
              onPressed: onPressed,
              label: [name, ?caption].join(', '),
              radius: _radius,
              isSelected: isHere,
              builder: (context, {required isHovered}) => Container(
                padding: const EdgeInsetsDirectional.fromSTEB(_padding, 4, _padding, 4),
                height: height,
                color: isHovered ? look.hover : null,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (picture != null)
                      Padding(
                        padding: const EdgeInsetsDirectional.only(top: 2, end: _iconGap),
                        child: FileIcon(picture),
                      ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.baseline,
                            textBaseline: TextBaseline.alphabetic,
                            children: [
                              Expanded(
                                child: Row(
                                  children: [
                                    Flexible(
                                      child: _Name(
                                        name,
                                        isCode: !isOwnFiles && row.name != rootArea,
                                        isLit: isLit,
                                      ),
                                    ),
                                    for (final (:title, :color) in marks)
                                      _Mark(title: title, color: color),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 12),
                              _Size(row.size),
                            ],
                          ),
                          if (hasLine)
                            SizedBox(
                              height: _lineHeight,
                              child: _Line(caption: row.place ?? caption, part: part, isLit: isLit),
                            ),
                          const Spacer(),
                          _Bar(share: row.size / most, standings: standings),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            for (final path in pointed)
              _Pointed(
                name: nameWithin(part.path, path),
                caption: captions[path],
                onPressed: () => onPointed(path),
              ),
          ],
        ),
      ),
    );
  }
}

final class _Name extends StatelessWidget {
  const _Name(this.name, {required this.isCode, required this.isLit});

  final String name;
  final bool isCode;
  final bool isLit;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    final start = isCode ? name.lastIndexOf('/') + 1 : 0;
    return Tooltip(
      message: name,
      excludeFromSemantics: true,
      waitDuration: const Duration(milliseconds: 700),
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: name.substring(0, start),
              style: TextStyle(color: look.inkSoft),
            ),
            TextSpan(text: name.substring(start)),
          ],
        ),
        textDirection: isCode ? TextDirection.ltr : null,
        maxLines: 1,
        softWrap: false,
        overflow: TextOverflow.ellipsis,
        style: (isCode ? CodeFont.of(context).at(14) : Type.body).copyWith(
          color: isLit ? look.companion : look.ink,
          height: 20 / 14,
        ),
      ),
    );
  }
}

final class _Line extends StatelessWidget {
  const _Line({required this.caption, required this.part, required this.isLit});

  final String? caption;
  final ProjectPart part;
  final bool isLit;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    return AnimatedSwitcher(
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 400),
      layoutBuilder: (current, previous) =>
          Stack(alignment: AlignmentDirectional.centerStart, children: [...previous, ?current]),
      child: Text(
        caption ?? (part.isFile ? '' : namesInside(part).take(_mostNamesInside).join(', ')),
        key: ValueKey(caption),
        textDirection: caption == null ? TextDirection.ltr : null,
        maxLines: 1,
        softWrap: false,
        overflow: TextOverflow.ellipsis,
        style: caption == null
            ? CodeFont.of(context).at(12).copyWith(color: look.inkSoft, height: 18 / 12)
            : Type.small.copyWith(color: isLit ? look.ink : look.inkSoft),
      ),
    );
  }
}

final class _Size extends StatelessWidget {
  const _Size(this.size);

  final int size;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    final numbers = NumberFormat.decimalPattern(Localizations.localeOf(context).toString());
    return Text(
      numbers.format(size),
      maxLines: 1,
      softWrap: false,
      style: Type.small.copyWith(color: look.inkSoft, fontFeatures: Type.numbers),
    );
  }
}

final class _Bar extends StatelessWidget {
  const _Bar({required this.share, required this.standings});

  final double share;
  final List<Standing> standings;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    return LayoutBuilder(
      builder: (context, constraints) => Container(
        width: switch (constraints.maxWidth * share) {
          < _shortestBar => 0,
          final width => width,
        },
        height: _barHeight,
        clipBehavior: Clip.antiAlias,
        alignment: AlignmentDirectional.centerStart,
        decoration: BoxDecoration(
          color: look.ink.withValues(alpha: _barStrength),
          borderRadius: BorderRadius.circular(_barHeight / 2),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final standing in Standing.values)
              if (standings.where((other) => other == standing).length case final count
                  when count > 0)
                Expanded(
                  flex: count,
                  child: standing == Standing.unreviewed
                      ? const SizedBox.shrink()
                      : ColoredBox(color: colorOfStanding(look, standing)),
                ),
          ],
        ),
      ),
    );
  }
}

final class _Mark extends StatelessWidget {
  const _Mark({required this.title, required this.color});

  final String title;
  final Color color;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.only(start: 7),
    child: Semantics(
      label: title,
      child: Container(
        width: 9,
        height: 9,
        decoration: BoxDecoration(
          border: Border.all(color: color, width: 2.5),
          shape: BoxShape.circle,
        ),
      ),
    ),
  );
}

final class _Pointed extends StatelessWidget {
  const _Pointed({required this.name, required this.caption, required this.onPressed});

  final String name;
  final String? caption;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    return Pressable(
      onPressed: onPressed,
      label: [name, ?caption].join(', '),
      radius: _radius,
      builder: (context, {required isHovered}) => Container(
        height: _pointedHeight,
        padding: const EdgeInsetsDirectional.only(
          start: _padding + fileIconSize + _iconGap,
          end: _padding,
        ),
        alignment: AlignmentDirectional.centerStart,
        color: isHovered ? look.hover : null,
        child: Text.rich(
          TextSpan(
            children: [
              TextSpan(text: name),
              if (caption case final caption?)
                TextSpan(
                  text: '   $caption',
                  style: Type.small.copyWith(color: look.ink),
                ),
            ],
          ),
          maxLines: 1,
          softWrap: false,
          overflow: TextOverflow.ellipsis,
          style: CodeFont.of(context).at(14).copyWith(color: look.companion, height: 20 / 14),
        ),
      ),
    );
  }
}
