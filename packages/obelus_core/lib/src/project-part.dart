import 'project-file.dart';
import 'reading-order.dart';

final class ProjectPart {
  const ProjectPart({required this.path, required this.name, required this.files});

  final String path;
  final String name;
  final List<FileEntry> files;

  bool get isFile => files.length == 1 && files.single.path == path;
}

bool isInFolder(String path, String folder) =>
    folder == rootArea ? !path.contains('/') : path.startsWith('$folder/');

String nameWithin(String folder, String path) =>
    folder != rootArea && isInFolder(path, folder) ? path.substring(folder.length + 1) : path;

List<ProjectPart> partsOf(List<FileEntry> files, {String? folder}) {
  if (folder == null) return _group(files, areaOf, (area) => area);
  final inside = files.where((file) => isInFolder(file.path, folder)).toList();
  final branching = _branchingFolder(folder, inside);
  return _group(
    inside,
    (path) => _childOf(branching, path) ?? path,
    (part) => nameWithin(isInFolder(part, branching) ? branching : folder, part),
  );
}

List<ProjectPart> _group(
  List<FileEntry> files,
  String Function(String path) partOf,
  String Function(String part) nameOf,
) {
  final groups = <String, List<FileEntry>>{};
  for (final file in files) {
    groups.putIfAbsent(partOf(file.path), () => []).add(file);
  }
  return [
    for (final MapEntry(key: part, value: files) in groups.entries)
      ProjectPart(path: part, name: nameOf(part), files: files),
  ];
}

String _branchingFolder(String folder, List<FileEntry> files) {
  final children = {for (final FileEntry(:path) in files) ?_childOf(folder, path)};
  return children.length == 1 ? _branchingFolder(children.single, files) : folder;
}

String? _childOf(String folder, String path) {
  final start = folder.length + 1;
  final end = path.startsWith('$folder/') ? path.indexOf('/', start) : -1;
  return end == -1 ? null : path.substring(0, end);
}
