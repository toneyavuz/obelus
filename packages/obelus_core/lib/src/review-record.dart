import 'anchor.dart';
import 'code-place.dart';
import 'json-file.dart';
import 'line-range.dart';
import 'note.dart';
import 'standing.dart';
import 'story.dart';
import 'talk.dart';

final class Visit {
  const Visit({required this.hash, required this.at});

  final String hash;
  final DateTime at;
}

final class ReviewRecord {
  const ReviewRecord({
    this.notes = const [],
    this.visits = const {},
    this.stories = const [],
    this.memories = const [],
    this.captions = const {},
    this.approvals = const {},
    this.lastTalk,
  });

  final List<Note> notes;
  final Map<String, Visit> visits;
  final List<Story> stories;
  final List<String> memories;
  final Map<String, String> captions;
  final Map<String, List<Approval>> approvals;
  final TalkEnd? lastTalk;

  ReviewRecord copyWith({
    List<Note>? notes,
    Map<String, Visit>? visits,
    List<Story>? stories,
    List<String>? memories,
    Map<String, String>? captions,
    Map<String, List<Approval>>? approvals,
    TalkEnd? lastTalk,
  }) => ReviewRecord(
    notes: notes ?? this.notes,
    visits: visits ?? this.visits,
    stories: stories ?? this.stories,
    memories: memories ?? this.memories,
    captions: captions ?? this.captions,
    approvals: approvals ?? this.approvals,
    lastTalk: lastTalk ?? this.lastTalk,
  );
}

ReviewRecord readRecord(Object? value) => switch (value) {
  null => const ReviewRecord(),
  {
    'notes': final List<Object?> notes,
    'visits': final Json visits,
    'stories': final List<Object?> stories,
  } =>
    ReviewRecord(
      notes: notes.map(_readNote).toList(),
      visits: {
        for (final MapEntry(key: path, value: visit) in visits.entries) path: _readVisit(visit),
      },
      stories: stories.map(_readStory).toList(),
      memories: _readMemories(value['memories']),
      captions: _readCaptions(value['captions']),
      approvals: _readApprovals(value['approvals']),
      lastTalk: _readTalk(value['lastTalk']),
    ),
  _ => throw const FormatException('the record of the project cannot be read'),
};

Json writeRecord(ReviewRecord record) => {
  'notes': record.notes.map(_writeNote).toList(),
  'visits': {
    for (final MapEntry(key: path, value: Visit(:hash, :at)) in record.visits.entries)
      path: {'hash': hash, 'at': at.toIso8601String()},
  },
  'stories': record.stories.map(_writeStory).toList(),
  'memories': record.memories,
  'captions': record.captions,
  'approvals': {
    for (final MapEntry(key: path, value: reviews) in record.approvals.entries)
      path: [
        for (final Approval(:hash, :at) in reviews) {'hash': hash, 'at': at.toIso8601String()},
      ],
  },
  if (record.lastTalk case TalkEnd(:final at, :final lines))
    'lastTalk': {
      'at': at.toIso8601String(),
      'lines': [
        for (final TalkLine(:text, :isReviewer, :place) in lines)
          {'text': text, 'isReviewer': isReviewer, if (place != null) ..._writePlace(place)},
      ],
    },
};

List<String> _readMemories(Object? value) => switch (value) {
  null => const [],
  final List<Object?> memories => memories.cast<String>().toList(),
  _ => throw const FormatException('the memories cannot be read'),
};

Map<String, String> _readCaptions(Object? value) => switch (value) {
  null => const {},
  final Json captions => captions.cast<String, String>(),
  _ => throw const FormatException('the captions cannot be read'),
};

Map<String, List<Approval>> _readApprovals(Object? value) => switch (value) {
  null => const {},
  final Json approvals => {
    for (final MapEntry(key: path, value: reviews) in approvals.entries)
      path: _readReviews(reviews),
  },
  _ => throw const FormatException('the approvals cannot be read'),
};

List<Approval> _readReviews(Object? value) => switch (value) {
  final List<Object?> reviews when reviews.isNotEmpty => reviews.map(_readApproval).toList(),
  _ => throw const FormatException('the reviews of a file cannot be read'),
};

Approval _readApproval(Object? value) => switch (value) {
  {'hash': final String hash, 'at': final String at} => Approval(
    hash: hash,
    at: DateTime.parse(at),
  ),
  _ => throw const FormatException('an approval cannot be read'),
};

TalkEnd? _readTalk(Object? value) => switch (value) {
  null => null,
  {'at': final String at, 'lines': final List<Object?> lines} => TalkEnd(
    at: DateTime.parse(at),
    lines: lines.map(_readTalkLine).toList(),
  ),
  _ => throw const FormatException('the last talk cannot be read'),
};

TalkLine _readTalkLine(Object? value) => switch (value) {
  {'text': final String text, 'isReviewer': final bool isReviewer} => TalkLine(
    text: text,
    isReviewer: isReviewer,
    place: switch (value) {
      {'path': final String path} => (path: path, lines: _readLines(value)),
      _ => null,
    },
  ),
  _ => throw const FormatException('a line of the talk cannot be read'),
};

Note _readNote(Object? value) => switch (value) {
  {
    'id': final String id,
    'path': final String path,
    'text': final String text,
    'writtenAt': final String writtenAt,
    'anchor': final Object? anchor,
    'newCode': final Object? newCode,
  } =>
    Note(
      id: id,
      path: path,
      text: text,
      writtenAt: DateTime.parse(writtenAt),
      anchor: anchor == null ? null : _readAnchor(anchor),
      newCode: newCode == null ? null : _readNewCode(newCode),
    ),
  _ => throw const FormatException('a note cannot be read'),
};

Json _writeNote(Note note) => {
  'id': note.id,
  'path': note.path,
  'text': note.text,
  'writtenAt': note.writtenAt.toIso8601String(),
  'anchor': switch (note.anchor) {
    Anchor(:final range, :final quote, :final before, :final after) => {
      'startLine': range.startLine,
      'endLine': range.endLine,
      'quote': quote,
      'before': before,
      'after': after,
    },
    null => null,
  },
  'newCode': switch (note.newCode) {
    NewCode(:final before, :final after, :final isApplied) => {
      'before': before,
      'after': after,
      'isApplied': isApplied,
    },
    null => null,
  },
};

Anchor _readAnchor(Object value) => switch (value) {
  {
    'startLine': final int startLine,
    'endLine': final int endLine,
    'quote': final String quote,
    'before': final String before,
    'after': final String after,
  } =>
    Anchor(range: LineRange(startLine, endLine), quote: quote, before: before, after: after),
  _ => throw const FormatException('the place of a note cannot be read'),
};

NewCode _readNewCode(Object value) => switch (value) {
  {
    'before': final List<Object?> before,
    'after': final List<Object?> after,
    'isApplied': final bool isApplied,
  } =>
    NewCode(before: before.cast<String>(), after: after.cast<String>(), isApplied: isApplied),
  _ => throw const FormatException('the new code of a note cannot be read'),
};

Visit _readVisit(Object? value) => switch (value) {
  {'hash': final String hash, 'at': final String at} => Visit(hash: hash, at: DateTime.parse(at)),
  _ => throw const FormatException('a visit cannot be read'),
};

Story _readStory(Object? value) => switch (value) {
  {
    'title': final String title,
    'example': final String example,
    'stops': final List<Object?> stops,
  } =>
    Story(title: title, example: example, stops: stops.map(_readStop).toList()),
  _ => throw const FormatException('a story cannot be read'),
};

Stop _readStop(Object? value) => switch (value) {
  {'path': final String path, 'title': final String title} => Stop(
    path: path,
    title: title,
    lines: _readLines(value),
  ),
  _ => throw const FormatException('a stop cannot be read'),
};

Json _writeStory(Story story) => {
  'title': story.title,
  'example': story.example,
  'stops': [
    for (final Stop(:title, :place) in story.stops) {..._writePlace(place), 'title': title},
  ],
};

LineRange? _readLines(Object? value) => switch (value) {
  {'startLine': final int startLine, 'endLine': final int endLine} => LineRange(startLine, endLine),
  _ => null,
};

Json _writePlace(CodePlace place) => {
  'path': place.path,
  if (place.lines case LineRange(:final startLine, :final endLine)) ...{
    'startLine': startLine,
    'endLine': endLine,
  },
};
