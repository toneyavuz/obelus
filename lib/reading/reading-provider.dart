import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:obelus_core/obelus_core.dart';

import '../project/project-provider.dart';

@immutable
final class ReadingPlace {
  const ReadingPlace({this.path, this.selection, this.topLine});

  final String? path;
  final LineRange? selection;
  final int? topLine;
}

final class CurrentPlace extends Notifier<ReadingPlace> {
  @override
  ReadingPlace build() {
    ref.watch(currentProjectProvider);
    return const ReadingPlace();
  }

  void open(String path) => state = ReadingPlace(path: path);

  void returnTo(ReadingPlace place, {int? topLine}) =>
      state = ReadingPlace(path: place.path, selection: place.selection, topLine: topLine);

  void select(LineRange? selection) => state = ReadingPlace(path: state.path, selection: selection);
}

final placeProvider = NotifierProvider<CurrentPlace, ReadingPlace>(CurrentPlace.new);

final openPathProvider = Provider<String?>(
  (ref) => ref.watch(placeProvider.select((place) => place.path)),
);

final openEntryProvider = Provider<FileEntry?>((ref) {
  final path = ref.watch(openPathProvider);
  return ref.watch(filesProvider).where((file) => file.path == path).firstOrNull;
});

final openContentProvider = FutureProvider<FileContent?>((ref) async {
  final (path, hash) = ref.watch(openEntryProvider.select((entry) => (entry?.path, entry?.hash)));
  final desk = await ref.watch(deskProvider.future);
  return desk == null || path == null || hash == null ? null : desk.readFile(path);
});

final shownContentProvider = Provider<FileContent?>((ref) {
  final content = ref.watch(openContentProvider).value;
  return content?.path == ref.watch(openPathProvider) ? content : null;
});

final placedNotesProvider = Provider<List<PlacedNote>>((ref) {
  final path = ref.watch(openPathProvider);
  final content = ref.watch(shownContentProvider);
  final lines = content == null ? const <String>[] : splitLines(content.text);
  return [
    for (final note in ref.watch(notesProvider))
      if (note.path == path)
        (
          note: note,
          placement: switch (note.anchor) {
            final anchor? when content != null => placeAnchor(anchor, lines),
            _ => null,
          },
        ),
  ];
});
