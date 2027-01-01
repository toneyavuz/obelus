import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:obelus_core/obelus_core.dart';

import '../project/project-provider.dart';
import '../reading/reading-provider.dart';
import '../walk/walk.dart';

List<String> foldersTo(String path, List<FileEntry> files) {
  final steps = [areaOf(path)];
  while (true) {
    final part = partsOf(
      files,
      folder: steps.last,
    ).where((part) => !part.isFile && isInFolder(path, part.path)).firstOrNull;
    if (part == null) return steps;
    steps.add(part.path);
  }
}

typedef Crumbs = ({List<String> folders, String? file});

final crumbsProvider = Provider<Crumbs>((ref) {
  final RoomState(:room, :trail) = ref.watch(roomProvider);
  final path = ref.watch(openPathProvider);
  if (room != Room.code || path == null) return (folders: trail, file: null);
  return (folders: foldersTo(path, ref.watch(filesToReadProvider)), file: path);
});
