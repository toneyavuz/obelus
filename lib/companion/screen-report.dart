import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:obelus_core/obelus_core.dart';
import 'package:path/path.dart' as p;

import '../code/code-view.dart';
import '../project/project-provider.dart';
import '../reading/reading-provider.dart';
import '../review/review-history.dart';
import '../walk/walk.dart';

const _mostLines = 1200;
const _linesAround = 200;
const _mostNamed = 20;
const _lastFiles = 3;
const _mostParts = 150;
const _pageNames = ['CLAUDE.md', 'AGENTS.md'];
const _mostPageLetters = 12000;

final class ScreenReporter {
  ScreenReporter(this._ref);

  final Ref _ref;
  final Map<String, String> _told = {};
  final Map<String, String> _toldHashes = {};
  final Set<String> _toldPages = {};
  bool _hasToldProject = false;

  void forget() {
    _told.clear();
    _toldHashes.clear();
    _toldPages.clear();
    _hasToldProject = false;
  }

  bool hasChangedSinceTold(FileContent content) => switch (_toldHashes[content.path]) {
    null => false,
    final hash => hash != content.hash,
  };

  Future<String> describeScreen() async {
    final RoomState(:room, :folder) = _ref.read(roomProvider);
    final entry = _ref.read(openEntryProvider);
    return [
      if (!_hasToldProject) ..._describeProject(),
      ...await _describePages(folder ?? rootArea),
      '<screen>',
      if (room == Room.map) ..._describeMap(folder),
      ..._describeWalk(_ref.read(walkProvider)),
      if (entry != null && room != Room.map) ...[
        'file: ${entry.path}, ${entry.lineCount} lines',
        if (_ref.read(codeViewProvider).lines case final lines?) 'in view: lines $lines',
        if (_ref.read(companionLightProvider) case final lines?) 'your light: lines $lines',
        if (_ref.read(placeProvider).selection case final lines?) 'the person points at: $lines',
        if (_ref.read(lookBackProvider) case final past?)
          'the person looks at the file as it was when they approved it at ${past.at.toLocal()}',
      ],
      '</screen>',
      if (entry != null && room != Room.map)
        await describeFile(entry.path, around: _ref.read(codeViewProvider).lines),
    ].join('\n');
  }

  Future<String> describeFile(String path, {LineRange? around}) async {
    final desk = _ref.read(deskProvider).requireValue!;
    final content = await desk.readFile(path);
    final notes = desk.notes.where((note) => note.path == path).toList();
    final lines = splitLines(content.text);
    final (first, last) = _partOf(lines.length, around);
    final version = '${content.hash} $first-$last';
    final isKnown = _told[path] == version;
    _told[path] = version;
    _toldHashes[path] = content.hash;
    return [
      ...await _describePages(p.posix.dirname(path)),
      if (!isKnown) ...[
        '<file path="$path">',
        for (var line = first; line <= last; line++) '$line ${lines[line - 1]}',
        if (last - first + 1 < lines.length)
          'These are lines $first-$last of ${lines.length}, read others with Read.',
        '</file>',
        if (_ref.read(standingsProvider)[path] == Standing.changed) await describeChange(path),
      ],
      if (notes.isNotEmpty) ...['<notes>', ...notes.map(_describeNote), '</notes>'],
    ].join('\n');
  }

  Future<String> describeChange(String path) async {
    final desk = _ref.read(deskProvider).requireValue!;
    final changes = await desk.changesOf(path);
    _toldHashes[path] = (await desk.readFile(path)).hash;
    if (changes == null) return 'Nothing in $path waits for the person.';
    return ['<change path="$path">', ..._describeLines(changes), '</change>'].join('\n');
  }

  Future<String> describeHistory(String path) async {
    final reviews = await _ref.read(deskProvider).requireValue!.reviewsOf(path);
    if (reviews.isEmpty) return 'The person never approved $path.';
    return [
      for (final (index, PastReview(:at, :changes)) in reviews.indexed) ...[
        '<review number="${index + 1}" at="${at.toLocal()}">',
        if (index == 0) 'The first approval.' else ..._describeLines(changes),
        '</review>',
      ],
      await describeChange(path),
    ].join('\n');
  }

  static List<String> _describeLines(List<LineChange> changes) {
    final told = [
      for (final LineChange(:lines, :at, :before) in changes) ...[
        switch (lines) {
          null => 'before line $at these lines were taken out:',
          final lines when before.isEmpty => 'lines $lines are new',
          final lines => 'lines $lines took the place of:',
        },
        ...before.map((line) => '- $line'),
      ],
    ];
    return [...told.take(_mostLines), if (told.length > _mostLines) 'and more'];
  }

  Future<List<String>> _describePages(String folder) async {
    final files = {for (final FileEntry(:path) in _ref.read(filesProvider)) path};
    final desk = _ref.read(deskProvider).requireValue!;
    final texts = <String>[];
    for (final part in _wayTo(folder)) {
      final page = _pageNames.map((name) => p.posix.join(part, name)).where(files.contains);
      if (page.firstOrNull case final path? when _toldPages.add(path)) {
        final FileContent(:text) = await desk.readFile(path);
        texts.addAll([
          '<page path="$path">',
          if (text.length <= _mostPageLetters)
            text.trimRight()
          else ...[
            text.substring(0, _mostPageLetters),
            'Read $path for the rest.',
          ],
          '</page>',
        ]);
      }
    }
    return texts;
  }

  static Iterable<String> _wayTo(String folder) {
    final steps = p.posix.split(folder);
    return [
      rootArea,
      for (var depth = 1; depth <= steps.length; depth++) p.posix.joinAll(steps.take(depth)),
    ];
  }

  List<String> _describeMap(String? folder) {
    if (folder == null) return const ['The person looks at the map of the project.'];
    final parts = partsOf(_ref.read(filesToReadProvider), folder: folder);
    return [
      'On the map the person has opened ${_nameOf(folder)}. What is in it:',
      ...parts.take(_mostParts).map(_describePart),
      if (parts.length > _mostParts) 'and ${parts.length - _mostParts} more',
    ];
  }

  String _describePart(ProjectPart part) {
    final standings = _ref.read(standingsProvider);
    if (part.isFile) return '${part.path}, ${standings[part.path]?.name}';
    int countOf(Standing standing) =>
        part.files.where((file) => standings[file.path] == standing).length;
    return '${_nameOf(part.path)}: ${part.files.length} files, '
        '${countOf(Standing.changed)} changed, ${countOf(Standing.reviewed)} reviewed';
  }

  static String _nameOf(String folder) => folder == rootArea ? 'files at the root' : folder;

  List<String> _describeWalk(Walk? walk) => walk == null
      ? const []
      : [
          'walk: "${walk.story.title}", example: ${walk.story.example}',
          for (final (index, stop) in walk.story.stops.indexed)
            'stop ${index + 1}: ${stop.title}, ${stop.path}${index == walk.index ? ' (here)' : ''}',
        ];

  List<String> _describeProject() {
    _hasToldProject = true;
    final desk = _ref.read(deskProvider).requireValue!;
    final Desk(:visits, :stories, :notes, :memories, :lastTalk) = desk;
    final files = _ref.read(filesToReadProvider);
    final standings = _ref.read(standingsProvider);
    final changed = [
      for (final FileEntry(:path) in files)
        if (standings[path] == Standing.changed) path,
    ];
    final gone = _ref.read(goneFilesProvider);
    return [
      '<project name="${desk.project.name}">',
      'Areas in a sensible reading order:',
      ...partsOf(files).map(_describePart),
      if (stories.isNotEmpty) ...[
        'Stories you walked on earlier days, the last one at the end:',
        for (final story in stories)
          '"${story.title}", ${story.stops.map((stop) => stop.title).join(', ')}',
      ],
      if (visits.isNotEmpty) ...[
        'The files you talked about last, the newest at the end:',
        ...desk.lastVisited(_lastFiles),
      ],
      if (lastTalk != null) ...[
        'How your last talk ended, ${_describeDay(lastTalk.at)}:',
        for (final TalkLine(:text, :isReviewer) in lastTalk.lines)
          '${isReviewer ? 'the person' : 'you'}: $text',
      ],
      'Files the person approved: ${standings.values.where((other) => other == Standing.reviewed).length}, '
          'changed after their approval: ${changed.length}, deleted after it: ${gone.length}.',
      ...changed.take(_mostNamed),
      if (notes.isNotEmpty) ...[
        'Your notes so far:',
        for (final note in notes.take(_mostNamed)) '${note.path}: ${note.text}',
      ],
      if (memories.isNotEmpty) ...[
        'What the person told you to remember. Keep to it in every answer:',
        ...memories,
      ],
      '</project>',
    ];
  }

  static String _describeDay(DateTime at) {
    return switch (_dayOf(DateTime.now()).difference(_dayOf(at.toLocal())).inDays) {
      0 => 'earlier today',
      1 => 'yesterday',
      final days => '$days days ago',
    };
  }

  static DateTime _dayOf(DateTime time) => DateTime.utc(time.year, time.month, time.day);

  static (int, int) _partOf(int lineCount, LineRange? around) {
    if (lineCount <= _mostLines) return (1, lineCount);
    final LineRange(:startLine, :endLine) = around ?? const LineRange.single(1);
    return (max(1, startLine - _linesAround), min(lineCount, endLine + _linesAround));
  }

  static String _describeNote(Note note) {
    final place = note.anchor == null ? 'whole file' : 'lines ${note.anchor!.range}';
    final standing = switch (note.newCode?.isApplied) {
      null => '',
      true => ', new code written',
      false => ', new code proposed',
    };
    return '[${note.id}] $place$standing: ${note.text}';
  }
}
