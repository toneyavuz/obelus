import 'dart:io';

import 'package:path/path.dart' as p;

import 'git.dart';

const _attributesFile = '.gitattributes';
const _attributes = ['linguist-generated', 'linguist-vendored'];

final _generatorList = RegExp(r'(^|/)\.openapi-generator/FILES$');

Future<List<String>> _readAttributes(String root, List<String> paths) async {
  if (!paths.any((path) => p.posix.basename(path) == _attributesFile)) return const [];
  final output = await Git(
    root,
  ).feed(['check-attr', '-z', '--stdin', ..._attributes], paths.map((path) => '$path\x00').join());
  final fields = output.split('\x00');
  return [
    for (var index = 0; index + 2 < fields.length; index += 3)
      if (fields[index + 2] == 'set' || fields[index + 2] == 'true') fields[index],
  ];
}

Future<List<String>> _readGeneratorLists(String root, List<String> paths) async {
  final found = <String>[];
  for (final list in paths.where(_generatorList.hasMatch)) {
    final folder = list.replaceFirstMapped(_generatorList, (match) => match.group(1)!);
    final file = File(p.join(root, list));
    if (!await file.exists()) continue;
    final lines = await file.readAsLines();
    found
      ..add(list)
      ..addAll(lines.where((line) => line.isNotEmpty).map((line) => folder + line));
  }
  return found;
}

Future<Set<String>> findDeclaredGenerated(String root, List<String> paths) async {
  final (marked, listed) = await (
    _readAttributes(root, paths),
    _readGeneratorLists(root, paths),
  ).wait;
  return {...marked, ...listed};
}
