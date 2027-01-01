import 'dart:math';

import 'package:collection/collection.dart';
import 'package:path/path.dart' as p;

import 'anchor.dart';
import 'content-shelf.dart';
import 'failure.dart';
import 'json-file.dart';
import 'note.dart';
import 'review-record.dart';
import 'standing.dart';
import 'story.dart';
import 'talk.dart';

const _idDigits = 8;

final _random = Random.secure();

String _newId() => List.generate(_idDigits, (_) => _random.nextInt(16).toRadixString(16)).join();

JsonFile recordFileOf(String dataFolder, String project) =>
    JsonFile(p.join(dataFolder, 'review', project, 'record.json'));

ContentShelf contentShelfOf(String dataFolder, String project) =>
    ContentShelf(p.join(dataFolder, 'review', project, 'content'));

final class ReviewStore {
  ReviewStore._(this._file, this._record);

  final JsonFile _file;
  ReviewRecord _record;

  static Future<ReviewStore> open(JsonFile file) async =>
      ReviewStore._(file, readRecord(await file.read()));

  List<Note> get notes => _record.notes;

  Map<String, Visit> get visits => _record.visits;

  List<Story> get stories => _record.stories;

  List<String> get memories => _record.memories;

  Map<String, String> get captions => _record.captions;

  Map<String, List<Approval>> get approvals => _record.approvals;

  TalkEnd? get lastTalk => _record.lastTalk;

  Note note(String id) =>
      _record.notes.firstWhereOrNull((note) => note.id == id) ??
      (throw const ObelusFailure(FailureCode.noteNotFound));

  Future<Note> addNote({
    required String path,
    required String text,
    Anchor? anchor,
    NewCode? newCode,
  }) async {
    final note = Note(
      id: _newId(),
      path: path,
      text: text,
      writtenAt: DateTime.now().toUtc(),
      anchor: anchor,
      newCode: newCode,
    );
    await _keep(_record.copyWith(notes: [..._record.notes, note]));
    return note;
  }

  Future<void> putNote(Note changed) => _keep(
    _record.copyWith(
      notes: [for (final note in _record.notes) note.id == changed.id ? changed : note],
    ),
  );

  Future<void> removeNote(String id) {
    final removed = note(id);
    return _keep(
      _record.copyWith(notes: _record.notes.whereNot((note) => note == removed).toList()),
    );
  }

  Future<void> addVisit(String path, String hash) => _keep(
    _record.copyWith(
      visits: {
        ..._record.visits,
        path: Visit(hash: hash, at: DateTime.now().toUtc()),
      },
    ),
  );

  Future<void> putStory(Story story) => _keep(
    _record.copyWith(
      stories: [
        for (final other in _record.stories)
          if (other.title != story.title) other,
        story,
      ],
    ),
  );

  Future<void> remember(String memory) =>
      _keep(_record.copyWith(memories: {..._record.memories, memory}.toList()));

  Future<void> forget(String memory) => _keep(
    _record.copyWith(memories: _record.memories.whereNot((kept) => kept == memory).toList()),
  );

  Future<void> caption(Map<String, String> captions) =>
      _keep(_record.copyWith(captions: {..._record.captions, ...captions}));

  Future<void> putApprovals(Map<String, List<Approval>> approvals) =>
      _keep(_record.copyWith(approvals: approvals));

  Future<void> keepTalk(List<TalkLine> lines) => _keep(
    _record.copyWith(
      lastTalk: TalkEnd(at: DateTime.now().toUtc(), lines: lines),
    ),
  );

  Future<void> _keep(ReviewRecord record) {
    _record = record;
    return _file.write(() => writeRecord(_record));
  }
}
