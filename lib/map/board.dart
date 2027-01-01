import 'dart:math';

import 'package:collection/collection.dart';
import 'package:obelus_core/obelus_core.dart';
import 'package:path/path.dart' as p;

const boardHeadingHeight = 34.0;
const boardGroupGap = 22.0;
const mostCaptionedFiles = 40;
const _mostNamedFiles = 100;
const _fewestRowsApart = 3;
const _mostWeighedGroups = 9;
const _step = 16.0;

bool canBeNamed(List<FileEntry> files) => files.length <= _mostNamedFiles;

bool isShownAsWave(List<FileEntry> files, String? folder) {
  final parts = partsOf(files, folder: folder);
  final folders = parts.whereNot((part) => part.isFile);
  return parts.map((part) => part.files.length).sum > _mostNamedFiles &&
      folders.length > parts.length / 2;
}

enum GroupKind { area, others, folders, files }

final class BoardRow {
  const BoardRow({required this.part, required this.name, this.place, this.isOwnFiles = false});

  final ProjectPart part;
  final String name;
  final String? place;
  final bool isOwnFiles;

  int get size => part.isFile ? part.files.single.lineCount : part.files.length;
}

final class BoardGroup {
  const BoardGroup({required this.kind, required this.rows, this.folder});

  final GroupKind kind;
  final String? folder;
  final List<BoardRow> rows;

  bool get hasLines => kind != GroupKind.files || rows.length <= mostCaptionedFiles;

  int get _fileCount => rows.map((row) => row.part.files.length).sum;
}

typedef BoardSlice = ({BoardGroup group, List<BoardRow> rows, bool isFirst});

List<BoardGroup> boardOf(List<FileEntry> files, {String? folder}) =>
    folder == null ? _boardOfProject(files) : _boardOfFolder(files, folder);

List<BoardGroup> boardOfFiles(List<FileEntry> files) => [
  for (final MapEntry(key: folder, value: files)
      in files.groupListsBy((file) => p.posix.split(file.path).first).entries)
    BoardGroup(
      kind: files.first.path == folder ? GroupKind.files : GroupKind.area,
      folder: folder,
      rows: [
        for (final file in files)
          BoardRow(
            part: ProjectPart(path: file.path, name: file.path, files: [file]),
            name: p.posix.basename(file.path),
            place: p.posix.dirname(nameWithin(folder, file.path)),
          ),
      ],
    ),
];

List<BoardGroup> _boardOfProject(List<FileEntry> files) {
  final byFolder = partsOf(files).groupListsBy((part) => part.path.split('/').first);
  final areas = [
    for (final MapEntry(key: folder, value: parts) in byFolder.entries)
      if (parts.length > 1)
        BoardGroup(
          kind: GroupKind.area,
          folder: folder,
          rows: _bySize([
            for (final part in parts)
              BoardRow(
                part: part,
                name: nameWithin(folder, part.path),
                isOwnFiles: part.path == folder,
              ),
          ]),
        ),
  ].sortedBy<num>((group) => -group._fileCount);
  final single = [
    for (final parts in byFolder.values)
      if (parts.length == 1) BoardRow(part: parts.single, name: parts.single.name),
  ];
  return [
    ...areas,
    if (single.isNotEmpty)
      BoardGroup(
        kind: areas.isEmpty ? GroupKind.folders : GroupKind.others,
        rows: [
          ..._bySize(single.where((row) => row.name != rootArea)),
          ...single.where((row) => row.name == rootArea),
        ],
      ),
  ];
}

List<BoardGroup> _boardOfFolder(List<FileEntry> files, String folder) {
  final rows = [
    for (final part in partsOf(files, folder: folder)) BoardRow(part: part, name: part.name),
  ];
  final folders = _bySize(rows.whereNot((row) => row.part.isFile));
  final own = rows.where((row) => row.part.isFile).toList();
  return [
    if (folders.isNotEmpty) BoardGroup(kind: GroupKind.folders, rows: folders),
    if (own.isNotEmpty) BoardGroup(kind: GroupKind.files, rows: own),
  ];
}

List<BoardRow> _bySize(Iterable<BoardRow> rows) => rows.sortedBy<num>((row) => -row.size);

({int files, int lines}) mostOf(List<BoardGroup> groups) {
  final rows = groups.expand((group) => group.rows);
  int most(Iterable<BoardRow> rows) => rows.map((row) => row.size).fold(1, max);
  return (
    files: most(rows.whereNot((row) => row.part.isFile)),
    lines: most(rows.where((row) => row.part.isFile)),
  );
}

List<String> namesInside(ProjectPart part) {
  final inside = partsOf(part.files, folder: part.path).sortedBy<num>(_weightOf);
  bool isTest(ProjectPart part) => part.isFile && isTestName(part.path);
  return [
    for (final folder in inside.whereNot((part) => part.isFile)) folder.name,
    for (final file in inside.where((part) => part.isFile).whereNot(isTest)) file.name,
    for (final test in inside.where(isTest)) test.name,
  ];
}

int _weightOf(ProjectPart part) => part.isFile ? -part.files.single.lineCount : -part.files.length;

List<List<BoardSlice>> columnsOf(
  List<BoardGroup> groups, {
  required double height,
  required int most,
  required double Function(BoardGroup group) rowHeightOf,
  required double Function(BoardRow row) extraOf,
}) {
  if (groups.isEmpty) return const [];
  double heightOf(BoardSlice slice) =>
      boardHeadingHeight +
      slice.rows.length * rowHeightOf(slice.group) +
      slice.rows.map(extraOf).sum;
  double tallness(List<BoardSlice> column) =>
      column.map(heightOf).sum + (column.length - 1) * boardGroupGap;
  final everything = tallness([
    for (final group in groups) (group: group, rows: group.rows, isFirst: true),
  ]);
  var best = [for (final group in groups) (group: group, rows: group.rows, isFirst: true)]
      .slices(groups.length)
      .toList();
  var leastCost = double.infinity;
  final ways = groups.length > _mostWeighedGroups ? 1 : 1 << (groups.length - 1);
  for (var room = everything / most; room < everything + _step; room += _step) {
    for (var breaks = 0; breaks < ways; breaks++) {
      final columns = _flow(
        groups,
        room,
        (group, row) => rowHeightOf(group) + extraOf(row),
        startsColumn: (index) => breaks >> (index - 1) & 1 == 1,
      );
      if (columns.length > most) continue;
      final cost = _costOf(columns, tallest: columns.map(tallness).max, height: height);
      if (cost < leastCost) (best, leastCost) = (columns, cost);
    }
  }
  return best;
}

double _costOf(List<List<BoardSlice>> columns, {required double tallest, required double height}) {
  final torn = columns.where((column) => column.any((slice) => !slice.isFirst));
  final mixed = torn.where((column) => column.length > 1);
  final overflow = max(0, tallest - height);
  return (overflow > 0 ? 40 + overflow : 0) +
      20 * torn.length +
      200 * mixed.length +
      tallest / 100 -
      columns.length / 10;
}

List<List<BoardSlice>> _flow(
  List<BoardGroup> groups,
  double room,
  double Function(BoardGroup group, BoardRow row) heightOf, {
  required bool Function(int index) startsColumn,
}) {
  final columns = <List<BoardSlice>>[[]];
  var left = room;
  void nextColumn() {
    columns.add([]);
    left = room;
  }

  for (final (index, group) in groups.indexed) {
    if (columns.last.isNotEmpty) {
      left -= boardGroupGap;
      final least =
          boardHeadingHeight +
          group.rows.take(_fewestRowsApart).map((row) => heightOf(group, row)).sum;
      if (startsColumn(index) || left < least) nextColumn();
    }
    var rows = <BoardRow>[];
    var isFirst = true;
    left -= boardHeadingHeight;
    for (final row in group.rows) {
      final height = heightOf(group, row);
      if (height > left && rows.isNotEmpty) {
        columns.last.add((group: group, rows: rows, isFirst: isFirst));
        nextColumn();
        left -= boardHeadingHeight;
        rows = [];
        isFirst = false;
      }
      rows.add(row);
      left -= height;
    }
    columns.last.add((group: group, rows: rows, isFirst: isFirst));
  }
  return columns;
}
