import 'dart:async';
import 'dart:math';

import 'package:collection/collection.dart';

import 'anchor.dart';
import 'content-hash.dart';
import 'content-shelf.dart';
import 'failure.dart';
import 'git.dart';
import 'line-change.dart';
import 'line-range.dart';
import 'note.dart';
import 'project-file.dart';
import 'project-info.dart';
import 'repository.dart';
import 'review-record.dart';
import 'review-store.dart';
import 'standing.dart';
import 'story.dart';
import 'talk.dart';
import 'text-edit.dart';

enum DeskChange { files, notes, visits, stories, memories, captions, standings }

typedef PlacedNote = ({Note note, AnchorPlacement? placement});

final class Desk {
  Desk({required this.project, required this._store, required this._contents})
    : _repository = Repository(project.root);

  final ProjectInfo project;
  final Repository _repository;
  final ReviewStore _store;
  final ContentShelf _contents;
  final StreamController<DeskChange> _changes = StreamController.broadcast(sync: true);
  Future<void>? _opening;
  Future<void> _judging = Future.value();

  Stream<DeskChange> get changes => _changes.stream;

  List<FileEntry> get files => _repository.files;

  List<Note> get notes => _store.notes;

  Map<String, Visit> get visits => _store.visits;

  List<String> lastVisited(int count) {
    final paths = visits.keys.sortedBy((path) => visits[path]!.at);
    return paths.sublist(max(0, paths.length - count));
  }

  List<Story> get stories => _store.stories;

  List<String> get memories => _store.memories;

  Map<String, String> get captions => _store.captions;

  Map<String, Standing> get standings => {
    for (final FileEntry(:path, :hash, :kind) in files)
      if (kind.isToRead || _store.approvals.containsKey(path))
        path: standingOf(hash, approval: _store.approvals[path]?.last),
  };

  List<String> get goneFiles => _store.approvals.keys.whereNot(_repository.has).sorted();

  TalkEnd? get lastTalk => _store.lastTalk;

  Future<void> open() => _opening ??= _start();

  Future<void> close() async {
    await _repository.stopWatching();
    _opening = null;
  }

  Future<void> recheck() async {
    try {
      if (await _repository.refresh()) await _followChanges();
    } on GitFailure {
      return;
    }
  }

  Future<FileContent> readFile(String path) async {
    await open();
    return _repository.read(path);
  }

  Future<void> visit(String path, String hash) async {
    if (_store.visits[path]?.hash == hash) return;
    await _store.addVisit(path, hash);
    _changes.add(DeskChange.visits);
  }

  Future<void> putStory(Story story) async {
    await _store.putStory(story);
    _changes.add(DeskChange.stories);
  }

  Future<void> remember(String memory) async {
    await _store.remember(memory);
    _changes.add(DeskChange.memories);
  }

  Future<void> forget(String memory) async {
    await _store.forget(memory);
    _changes.add(DeskChange.memories);
  }

  Future<void> caption(Map<String, String> captions) async {
    await _store.caption(captions);
    _changes.add(DeskChange.captions);
  }

  Future<List<LineChange>?> changesOf(String path) async {
    if (standings[path] != Standing.changed) return null;
    final before = await _contents.read(_store.approvals[path]!.last.hash);
    if (before == null) return null;
    return changesBetween(splitLines(before), splitLines((await readFile(path)).text));
  }

  Future<List<PastReview>> reviewsOf(String path) async {
    final reviews = <PastReview>[];
    for (final Approval(:hash, :at) in _store.approvals[path] ?? const <Approval>[]) {
      final text = await _contents.read(hash);
      if (text == null) continue;
      final before = reviews.lastOrNull?.content.text;
      reviews.add(
        PastReview(
          at: at,
          content: FileContent(path: path, hash: hash, text: text),
          changes: before == null ? const [] : changesBetween(splitLines(before), splitLines(text)),
        ),
      );
    }
    return reviews;
  }

  // Each of these reads what is approved, waits, and writes it back, so two at once would lose one.
  Future<void> _judge(Future<void> Function() act) {
    final done = _judging.then((_) => act());
    _judging = done.catchError((Object _) {});
    return done;
  }

  Future<void> approve(Iterable<FileContent> contents) => _judge(() async {
    final now = DateTime.now().toUtc();
    final approvals = {..._store.approvals};
    for (final FileContent(:path, :hash, :text) in contents) {
      final earlier = approvals[path] ?? const [];
      if (earlier.lastOrNull?.hash == hash) continue;
      await _contents.put(hash, text);
      approvals[path] = [...earlier, Approval(hash: hash, at: now)];
    }
    await _keepApprovals(approvals);
  });

  Future<void> withdrawApproval(String path) => _judge(() async {
    final approvals = {..._store.approvals};
    final reviews = approvals.remove(path) ?? const [];
    if (reviews.length > 1) approvals[path] = reviews.sublist(0, reviews.length - 1);
    await _keepApprovals(approvals);
  });

  Future<void> approveGone(Iterable<String> paths) => _judge(() async {
    final gone = {...paths}.whereNot(_repository.has).toSet();
    await _keepApprovals({
      for (final MapEntry(key: path, value: reviews) in _store.approvals.entries)
        if (!gone.contains(path)) path: reviews,
    });
  });

  Future<void> _keepApprovals(Map<String, List<Approval>> approvals) async {
    await _store.putApprovals(approvals);
    await _contents.keepOnly({for (final Approval(:hash) in approvals.values.flattened) hash});
    _changes.add(DeskChange.standings);
  }

  Future<void> keepTalk(List<TalkLine> lines) => _store.keepTalk(lines);

  Future<Note> addNote({
    required String path,
    required String text,
    LineRange? lines,
    List<String>? replacement,
  }) async {
    final content = splitLines((await readFile(path)).text);
    if (lines != null) _assertInside(lines, content);
    if (replacement != null && lines == null) {
      throw const ObelusFailure(FailureCode.newCodeNeedsLines);
    }
    final note = await _store.addNote(
      path: path,
      text: text,
      anchor: lines == null ? null : createAnchor(content, lines),
      newCode: replacement == null || lines == null
          ? null
          : NewCode(
              before: content.sublist(lines.startLine - 1, lines.endLine),
              after: replacement,
            ),
    );
    _changes.add(DeskChange.notes);
    return note;
  }

  Future<void> removeNote(String id) async {
    await _store.removeNote(id);
    _changes.add(DeskChange.notes);
  }

  Future<void> turnNewCode(String id) async {
    final note = _store.note(id);
    final Note(:path, :anchor, :newCode) = note;
    if (anchor == null || newCode == null) throw const ObelusFailure(FailureCode.noNewCode);
    final content = await readFile(path);
    if (textHash(content.text) != content.hash) throw const ObelusFailure(FailureCode.notUtf8);
    final lines = splitLines(content.text);
    final placement = placeAnchor(anchor, lines);
    final NewCode(:before, :after, :isApplied) = newCode;
    final (there, code) = isApplied ? (after, before) : (before, after);
    final found = lines.skip(placement.range.startLine - 1).take(there.length);
    if (placement.state == AnchorState.changed || !found.toList().equals(there)) {
      throw const ObelusFailure(FailureCode.codeChanged);
    }
    final text = replaceLines(content.text, placement.range, code);
    final start = placement.range.startLine;
    await _repository.write(path, text);
    await _store.putNote(
      note.copyWith(
        anchor: createAnchor(splitLines(text), LineRange(start, start + code.length - 1)),
        newCode: newCode.turned(),
      ),
    );
    _changes.add(DeskChange.notes);
    if (await _repository.refresh()) await _followChanges();
  }

  Future<void> _start() async {
    try {
      await _repository.watch(recheck);
      await _repository.refresh();
      await _moveApprovals();
      await _moveNotes();
    } on Object {
      await _repository.stopWatching();
      _opening = null;
      rethrow;
    }
  }

  Future<void> _followChanges() async {
    await _moveApprovals();
    _changes
      ..add(DeskChange.files)
      ..add(DeskChange.standings);
    if (await _moveNotes()) _changes.add(DeskChange.notes);
  }

  Future<void> _moveApprovals() async {
    if (goneFiles.isEmpty) return;
    await _judge(() async {
      final approvals = {..._store.approvals};
      final gone = goneFiles.groupListsBy((path) => approvals[path]!.last.hash);
      final unreviewed = files
          .where((file) => file.kind.isToRead && !approvals.containsKey(file.path))
          .groupListsBy((file) => file.hash);
      var hasMoved = false;
      for (final MapEntry(key: hash, value: from) in gone.entries) {
        final to = unreviewed[hash] ?? const [];
        if (from.length != 1 || to.length != 1) continue;
        approvals[to.single.path] = approvals.remove(from.single)!;
        hasMoved = true;
      }
      if (hasMoved) await _store.putApprovals(approvals);
    });
  }

  Future<bool> _moveNotes() async {
    final texts = <String, List<String>>{};
    var hasMoved = false;
    for (final note in _store.notes) {
      final Note(:path, :anchor) = note;
      if (anchor == null || !_repository.has(path)) continue;
      final lines = texts[path] ??= splitLines((await _repository.read(path)).text);
      final placement = placeAnchor(anchor, lines);
      if (placement.state != AnchorState.moved) continue;
      await _store.putNote(note.copyWith(anchor: anchor.movedTo(placement.range)));
      hasMoved = true;
    }
    return hasMoved;
  }

  static void _assertInside(LineRange range, List<String> lines) {
    final endsWithLine = lines.length > 1 && lines.last.isEmpty;
    final lineCount = endsWithLine ? lines.length - 1 : lines.length;
    if (range.startLine < 1 || range.endLine > lineCount || range.length < 1) {
      throw const ObelusFailure(FailureCode.linesOutsideFile);
    }
    if (range.length > quoteLimit) throw const ObelusFailure(FailureCode.tooManyLines);
  }
}
