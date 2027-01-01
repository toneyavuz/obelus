import 'anchor.dart';

final class NewCode {
  const NewCode({required this.before, required this.after, this.isApplied = false});

  final List<String> before;
  final List<String> after;
  final bool isApplied;

  NewCode turned() => NewCode(before: before, after: after, isApplied: !isApplied);
}

final class Note {
  const Note({
    required this.id,
    required this.path,
    required this.text,
    required this.writtenAt,
    this.anchor,
    this.newCode,
  });

  final String id;
  final String path;
  final String text;
  final DateTime writtenAt;
  final Anchor? anchor;
  final NewCode? newCode;

  Note copyWith({Anchor? anchor, NewCode? newCode}) => Note(
    id: id,
    path: path,
    text: text,
    writtenAt: writtenAt,
    anchor: anchor ?? this.anchor,
    newCode: newCode ?? this.newCode,
  );
}

String describeNotes(Iterable<Note> notes) => notes.map(_describe).join('\n');

String _describe(Note note) {
  final Note(:path, :anchor, :text, :newCode) = note;
  return [
    '- `$path${anchor == null ? '' : ':${anchor.range}'}`',
    '  $text',
    if (newCode != null && !newCode.isApplied) ...[
      '  ```',
      for (final line in newCode.after) '  $line',
      '  ```',
    ],
  ].join('\n');
}
