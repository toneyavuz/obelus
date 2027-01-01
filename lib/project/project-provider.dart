import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:obelus_core/obelus_core.dart';

final shelfProvider = Provider<ProjectShelf>(
  (ref) => throw UnimplementedError('the shelf is opened before the app starts'),
);

final projectsProvider = Provider<List<ProjectInfo>>((ref) {
  final shelf = ref.watch(shelfProvider);
  final watching = shelf.changes.listen((_) => ref.invalidateSelf());
  ref.onDispose(watching.cancel);
  return shelf.projects;
});

final class CurrentProject extends Notifier<String?> {
  @override
  String? build() => ref.read(shelfProvider).projects.firstOrNull?.id;

  void show(String id) {
    state = id;
    unawaited(ref.read(shelfProvider).remember(id));
  }

  Future<void> open(String folder) async {
    final project = await ref.read(shelfProvider).add(folder);
    state = project.id;
  }

  Future<void> forget(String id) async {
    final shelf = ref.read(shelfProvider);
    await shelf.forget(id);
    if (state == id) state = shelf.projects.firstOrNull?.id;
  }
}

final currentProjectProvider = NotifierProvider<CurrentProject, String?>(CurrentProject.new);

final class ProjectOpener extends Notifier<FailureCode?> {
  @override
  FailureCode? build() => null;

  Future<void> open(String folder) async {
    try {
      await ref.read(currentProjectProvider.notifier).open(folder);
      state = null;
    } on ObelusFailure catch (failure) {
      state = failure.code;
    }
  }

  void forgive() => state = null;
}

final projectOpenerProvider = NotifierProvider<ProjectOpener, FailureCode?>(ProjectOpener.new);

final deskProvider = FutureProvider<Desk?>((ref) async {
  final id = ref.watch(currentProjectProvider);
  if (id == null) return null;
  final desk = await ref.watch(shelfProvider).use(id);
  final waking = AppLifecycleListener(onResume: () => unawaited(desk.recheck()));
  ref.onDispose(waking.dispose);
  return desk;
});

Value _watchDesk<Value>(
  Ref ref,
  Set<DeskChange> meant,
  Value Function(Desk) read,
  Value whenClosed,
) {
  final desk = ref.watch(deskProvider).value;
  if (desk == null) return whenClosed;
  final watching = desk.changes.where(meant.contains).listen((_) => ref.invalidateSelf());
  ref.onDispose(watching.cancel);
  return read(desk);
}

final filesProvider = Provider<List<FileEntry>>(
  (ref) => _watchDesk(ref, {DeskChange.files}, (desk) => desk.files, const []),
);

final filesToReadProvider = Provider<List<FileEntry>>((ref) {
  final standings = ref.watch(standingsProvider);
  return [
    for (final file in ref.watch(filesProvider))
      if (file.kind.isToRead || standings.containsKey(file.path)) file,
  ];
});

final notesProvider = Provider<List<Note>>(
  (ref) => _watchDesk(ref, {DeskChange.notes}, (desk) => desk.notes, const []),
);

final visitsProvider = Provider<Map<String, Visit>>(
  (ref) => _watchDesk(ref, {DeskChange.visits}, (desk) => desk.visits, const {}),
);

final storiesProvider = Provider<List<Story>>(
  (ref) => _watchDesk(ref, {DeskChange.stories}, (desk) => desk.stories, const []),
);

final memoriesProvider = Provider<List<String>>(
  (ref) => _watchDesk(ref, {DeskChange.memories}, (desk) => desk.memories, const []),
);

final captionsProvider = Provider<Map<String, String>>(
  (ref) => _watchDesk(ref, {DeskChange.captions}, (desk) => desk.captions, const {}),
);

final standingsProvider = Provider<Map<String, Standing>>(
  (ref) => _watchDesk(ref, {DeskChange.standings}, (desk) => desk.standings, const {}),
);

final goneFilesProvider = Provider<List<String>>(
  (ref) => _watchDesk(ref, {DeskChange.standings}, (desk) => desk.goneFiles, const []),
);
