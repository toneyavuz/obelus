import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:obelus_core/obelus_core.dart';

import '../companion/companion.dart';
import '../project/project-provider.dart';
import '../reading/reading-provider.dart';
import '../voice/hearing.dart';
import '../walk/wayfinder.dart';
import 'review-history.dart';

final openStandingProvider = Provider<Standing?>(
  (ref) => ref.watch(standingsProvider)[ref.watch(openPathProvider)],
);

final _changesProvider = FutureProvider<List<LineChange>?>((ref) async {
  final content = ref.watch(shownContentProvider);
  final isChanged = ref.watch(openStandingProvider) == Standing.changed;
  if (content == null || !isChanged) return null;
  return ref.read(deskProvider).value?.changesOf(content.path);
});

final visibleChangesProvider = Provider<List<LineChange>?>(
  (ref) => ref.watch(lookBackProvider)?.changes ?? ref.watch(openChangesProvider),
);

// While the changes of another file are being read, the provider still holds the one before.
final openChangesProvider = Provider<List<LineChange>?>((ref) {
  final changes = ref.watch(_changesProvider);
  return changes.isLoading ? null : changes.value;
});

int countOfLines(List<LineChange> changes) => changes.fold(
  0,
  (sum, change) => sum + (change.count == 0 ? change.before.length : change.count),
);

// What changed after an approval comes before what was never reviewed.
final nextToReviewProvider = Provider<String?>((ref) {
  final here = ref.watch(openPathProvider);
  final standings = ref.watch(standingsProvider);
  final paths = [for (final FileEntry(:path) in ref.watch(filesToReadProvider)) path];
  final after = here == null ? 0 : paths.indexOf(here) + 1;
  final others = [...paths.skip(after), ...paths.take(after)].where((path) => path != here);
  String? next(Standing standing) =>
      others.where((path) => standings[path] == standing).firstOrNull;
  return next(Standing.changed) ?? next(Standing.unreviewed);
});

final class ShownStanding extends Notifier<Standing?> {
  @override
  Standing? build() {
    ref.watch(currentProjectProvider);
    return null;
  }

  void show(Standing? standing) => state = standing;

  void toggle(Standing standing) => show(state == standing ? null : standing);
}

final shownStandingProvider = NotifierProvider<ShownStanding, Standing?>(ShownStanding.new);

final class Reviewer {
  const Reviewer(this._ref);

  final Ref _ref;

  Future<void> approveOpenFile() async {
    final content = _ref.read(shownContentProvider);
    final standing = _ref.read(openStandingProvider);
    if (_ref.read(lookBackProvider) != null) return;
    if (content == null || standing == null || standing == Standing.reviewed) return;
    await _ref.read(deskProvider).value?.approve([content]);
    if (_ref.read(hearingProvider).isOn) {
      _ref.read(companionProvider.notifier).goOnAfterApproval(content.path);
    }
  }

  void openNext() {
    final path = _ref.read(nextToReviewProvider);
    if (path != null) unawaited(_ref.read(wayfinderProvider).visit((path: path, lines: null)));
  }

  Future<void> withdrawFromOpenFile() async {
    final path = _ref.read(openPathProvider);
    if (path != null) await _ref.read(deskProvider).value?.withdrawApproval(path);
  }
}

final reviewerProvider = Provider<Reviewer>(Reviewer.new);
