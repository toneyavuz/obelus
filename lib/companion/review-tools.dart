import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:obelus_core/obelus_core.dart';

import '../project/project-provider.dart';
import '../walk/cue.dart';
import '../walk/performer.dart';
import '../walk/walk.dart';
import 'companion.dart';
import 'screen-report.dart';
import 'trial-keeper.dart';

const _mostListed = 400;
final _lastLineEnd = RegExp(r'\r?\n$');
final _wholeProject = RegExp(r'^[./]*$');

final screenReporterProvider = Provider<ScreenReporter>(ScreenReporter.new);

final reviewToolsProvider = Provider<ReviewTools>(ReviewTools.new);

final _stopFields = {
  'path': textField('Path inside the project'),
  'title': textField('What happens here, in one to three words'),
  'start_line': numberField('First line', isRequired: false),
  'end_line': numberField('Last line', isRequired: false),
};

final class ReviewTools {
  ReviewTools(this._ref);

  final Ref _ref;
  final Set<String> _newNotes = {};
  Walk? _plannedWalk;

  Desk get _desk => _ref.read(deskProvider).requireValue!;

  Walk? get _walk => _plannedWalk ?? _ref.read(walkProvider);

  ScreenReporter get _reporter => _ref.read(screenReporterProvider);

  void _perform(Cue cue) => _ref.read(companionProvider.notifier).perform(cue);

  void beginTurn() {
    _plannedWalk = null;
    _newNotes.clear();
    _ref.read(trialProvider.notifier).clear();
  }

  ToolDesk get desk => ToolDesk([
    ReviewTool(
      name: 'show',
      description:
          'Put your light on lines of the open file and say something while it is there. Give '
          'values to write beside lines what your example has become in them.',
      fields: {
        'start_line': numberField('First line of the light'),
        'end_line': numberField('Last line of the light'),
        'say': textField('Exactly what you say, one or two short sentences'),
        'values': listField(
          'One short value for each line where the example changes',
          of: {
            'line': numberField('The line'),
            'value': textField('The value there, at most 40 characters'),
          },
          isRequired: false,
        ),
      },
      run: _show,
    ),
    ReviewTool(
      name: 'plan_walk',
      description:
          'Begin a walk that follows one story through the code in the order things happen. The '
          'person sees its stops as a line at the top. Takes them to the first stop and answers '
          'with its code. One or two stops are enough to begin.',
      fields: {
        'title': textField('The story in three to six words, in the language of the talk'),
        'example': textField('The concrete case you follow, with a name and numbers, one line'),
        'stops': listField('The first stops', of: _stopFields),
      },
      run: _planWalk,
    ),
    ReviewTool(
      name: 'add_stops',
      description: 'Make the walk longer by the stops that come next.',
      fields: {'stops': listField('The next stops, in order', of: _stopFields)},
      run: _addStops,
    ),
    ReviewTool(
      name: 'go_to_stop',
      description: 'Take the person to a stop, counted from 1. Answers with its code.',
      fields: {'stop': numberField('Number of the stop')},
      run: _goToStop,
    ),
    ReviewTool(
      name: 'open_file',
      description: 'Take the person to a file outside the walk. Answers with its code.',
      fields: {
        'path': textField('Path inside the project'),
        'start_line': numberField('First line to light', isRequired: false),
        'end_line': numberField('Last line to light', isRequired: false),
      },
      run: _openFile,
    ),
    ReviewTool(
      name: 'show_map',
      description:
          'Show the map of the project: the stories you walked as lines, and below them its folders '
          'and files with what they are for. Give paths to light them.',
      fields: {'paths': listField('Files or folders to light', isRequired: false)},
      run: _showMap,
    ),
    ReviewTool(
      name: 'list_files',
      description:
          'List the files of one standing. Changed files changed after the person approved them. '
          'Reviewed files are approved as they are. Unreviewed files were never approved.',
      fields: {
        'standing': textField('changed, reviewed or unreviewed'),
        'folder': textField('Folder inside the project', isRequired: false),
      },
      run: _listFiles,
    ),
    ReviewTool(
      name: 'read_change',
      description: 'Read what changed in a file since the person approved it, old lines and new.',
      fields: {'path': textField('Path inside the project')},
      run: _readChange,
    ),
    ReviewTool(
      name: 'read_history',
      description:
          'Read when the person approved a file, every time, and what had changed since the time '
          'before.',
      fields: {'path': textField('Path inside the project')},
      run: (input) async => _reporter.describeHistory(_knownPath(_textIn(input, 'path'))),
    ),
    ReviewTool(
      name: 'approve',
      description:
          'Write down that the person approves files as they are now. Only when the person said so '
          'about exactly these files, never on your own judgement. For a deleted file it means that '
          'the person agrees to its removal.',
      fields: {'paths': listField('Files the person approved')},
      run: _approve,
    ),
    if (TrialBench.isAvailable)
      ReviewTool(
        name: 'try_code',
        description:
            'Run a command in a throwaway copy of the project and get its output. The copy has the '
            'dependencies, but no network, no .env files and no database. Nothing in it reaches '
            'the project. Give files to add tests or to try other code in the copy.',
        fields: {
          'title': textField('What is tried, in two to six words, in the language of the talk'),
          'command': textField('The command, run by sh at the root of the copy'),
          'files': listField(
            'Files to write into the copy first',
            of: {
              'path': textField('Path inside the project'),
              'text': textField('The whole text of the file'),
            },
            isRequired: false,
          ),
        },
        run: _tryCode,
      ),
    ReviewTool(
      name: 'remember',
      description:
          'Keep in mind for every later talk about this project what the person wants: how to '
          'talk, which word to use, a decision, a fact that the code does not show.',
      fields: {
        'text': textField('One sentence in the language of the talk, clear without this talk'),
      },
      run: _remember,
    ),
    ReviewTool(
      name: 'forget',
      description: 'Drop what you remember when it no longer holds.',
      fields: {'text': textField('The sentence, word for word as you remember it')},
      run: _forget,
    ),
    ReviewTool(
      name: 'write_note',
      description:
          'Keep what the two of you agreed on as a note beside the code. Give replacement to add '
          'the new code that you propose in place of exactly these lines.',
      fields: {
        'text': textField('The note, one or two sentences in the language of the talk'),
        'path': textField('The file, when it is not the open one', isRequired: false),
        'start_line': numberField('First line, left out for the whole file', isRequired: false),
        'end_line': numberField('Last line', isRequired: false),
        'replacement': textField('The new code, with its indentation', isRequired: false),
      },
      run: _writeNote,
    ),
    ReviewTool(
      name: 'apply_note',
      description: 'Write the new code of a note into the file. Only when the person told you to.',
      fields: {'note': textField('Id of the note')},
      run: _applyNote,
    ),
    ReviewTool(
      name: 'undo_note',
      description: 'Put the old code back that a note replaced in the file.',
      fields: {'note': textField('Id of the note')},
      run: _undoNote,
    ),
    ReviewTool(
      name: 'remove_note',
      description: 'Take a note away that is settled or no longer wanted.',
      fields: {'note': textField('Id of the note')},
      run: _removeNote,
    ),
  ]);

  Future<String> _show(Json input) async {
    final path = _ref.read(performerProvider.notifier).scriptPath;
    if (path == null) throw const ToolRefusal('no file is open, open one first');
    final lines = _linesIn(input) ?? (throw const ToolRefusal('start_line is missing'));
    final lineCount = _lineCountOf(path);
    final values = switch (input['values']) {
      final List<Object?> values => {
        for (final value in values)
          if (value is Json) _numberIn(value, 'line') ?? 0: _textIn(value, 'value'),
      },
      _ => const <int, String>{},
    };
    if (lines.endLine > lineCount || values.keys.any((line) => line < 1 || line > lineCount)) {
      throw ToolRefusal('$path has lines 1-$lineCount');
    }
    _perform(Speak(_textIn(input, 'say'), path: path, lines: lines, values: values));
    return 'The person sees and hears this. Do not say it again.';
  }

  Future<String> _planWalk(Json input) => _arrive(
    Walk(
      Story(
        title: _textIn(input, 'title'),
        example: _textIn(input, 'example'),
        stops: _stopsIn(input),
      ),
    ),
  );

  Future<String> _addStops(Json input) async {
    final walk = _walk ?? (throw const ToolRefusal('there is no walk, plan one first'));
    final story = walk.story.withStops(_stopsIn(input));
    _plannedWalk = Walk(story, index: walk.index);
    if (_ref.read(walkProvider) case final shown? when shown.story.title == story.title) {
      _ref.read(walkProvider.notifier).begin(Walk(story, index: shown.index));
    }
    await _desk.putStory(story);
    return 'The walk has ${story.stops.length} stops now.';
  }

  Future<String> _goToStop(Json input) {
    final walk = _walk ?? (throw const ToolRefusal('there is no walk, plan one first'));
    final count = walk.story.stops.length;
    final index = (_numberIn(input, 'stop') ?? 0) - 1;
    if (index < 0 || index >= count) throw ToolRefusal('the walk has stops 1-$count');
    return _arrive(walk.at(index));
  }

  Future<String> _arrive(Walk walk) async {
    final Walk(:story, :index, :stop) = _plannedWalk = walk;
    _perform(Arrive(stop, walk: walk));
    await _desk.putStory(story);
    return 'You are at stop ${index + 1} of ${story.stops.length}, "${stop.title}".\n'
        '${await _reporter.describeFile(stop.path, around: stop.lines)}';
  }

  Future<String> _openFile(Json input) async {
    final stop = _stopIn(input);
    _perform(Arrive(stop));
    return _reporter.describeFile(stop.path, around: stop.lines);
  }

  Future<String> _showMap(Json input) async {
    final named = switch (input['paths']) {
      final List<Object?> paths => paths.whereType<String>().toSet(),
      _ => const <String>{},
    };
    _perform(
      ShowMap({
        for (final FileEntry(:path) in _ref.read(filesProvider))
          if (named.any((name) => path == name || path.startsWith('$name/'))) path,
      }),
    );
    return 'The person sees the map.';
  }

  Future<String> _listFiles(Json input) async {
    final standing =
        Standing.values.asNameMap()[_textIn(input, 'standing')] ??
        (throw const ToolRefusal('standing is changed, reviewed or unreviewed'));
    final standings = _ref.read(standingsProvider);
    final found = [
      for (final FileEntry(:path, :lineCount) in _filesIn(input['folder']))
        if (standings[path] == standing) '$path, $lineCount lines',
    ];
    final gone = standing == Standing.changed ? _ref.read(goneFilesProvider) : const <String>[];
    return [
      '${standing.name}: ${found.length}',
      ...found.take(_mostListed),
      if (found.length > _mostListed) 'and ${found.length - _mostListed} more, ask for one folder',
      if (gone.isNotEmpty) ...['Deleted: ${gone.length}', ...gone.take(_mostListed)],
    ].join('\n');
  }

  Future<String> _readChange(Json input) =>
      _reporter.describeChange(_knownPath(_textIn(input, 'path')));

  Future<String> _approve(Json input) async {
    _assertPersonSpoke();
    final paths = switch (input['paths']) {
      final List<Object?> paths when paths.isNotEmpty => paths.whereType<String>(),
      _ => throw const ToolRefusal('paths is empty'),
    };
    final gone = _desk.goneFiles.where(paths.contains).toList();
    final contents = [
      for (final path in paths)
        if (!gone.contains(path)) await _desk.readFile(_knownPath(path)),
    ];
    final unheard = contents.where(_reporter.hasChangedSinceTold).map((content) => content.path);
    if (unheard.isNotEmpty) {
      throw ToolRefusal(
        'changed again since you spoke about it: ${unheard.join(', ')}. '
        'Read the change, tell the person, and ask once more',
      );
    }
    await _desk.approve(contents);
    if (gone.isNotEmpty) await _desk.approveGone(gone);
    return 'Written down. Changed files that still wait: ${_countOf(Standing.changed)}.';
  }

  void _assertPersonSpoke() {
    if (!_ref.read(companionProvider.notifier).hasWordsOfPerson) {
      throw const ToolRefusal('only the person decides this, ask them first');
    }
  }

  int _countOf(Standing standing) =>
      _desk.standings.values.where((other) => other == standing).length;

  Future<String> _tryCode(Json input) async {
    final bench = _ref.read(trialBenchProvider) ?? (throw const ToolRefusal('no project is open'));
    final files = switch (input['files']) {
      final List<Object?> files => {
        for (final file in files.whereType<Json>()) _textIn(file, 'path'): _textIn(file, 'text'),
      },
      _ => const <String, String>{},
    };
    try {
      final TrialResult(:exitCode, :output) = await _ref
          .read(trialProvider.notifier)
          .run(
            bench,
            title: _textIn(input, 'title'),
            files: files,
            command: _textIn(input, 'command'),
          );
      return [
        exitCode == null ? 'It was stopped before it ended.' : 'It ended with $exitCode.',
        output,
      ].join('\n');
    } on ObelusFailure {
      throw const ToolRefusal('files can only be written inside the copy, not into dependencies');
    }
  }

  Future<String> _remember(Json input) async {
    await _desk.remember(_textIn(input, 'text').trim());
    return 'You will remember it.';
  }

  Future<String> _forget(Json input) async {
    final text = _textIn(input, 'text').trim();
    final memories = _desk.memories;
    if (!memories.contains(text)) {
      throw ToolRefusal(['you remember no such thing, only:', ...memories].join('\n'));
    }
    await _desk.forget(text);
    return 'It is gone.';
  }

  Future<String> _writeNote(Json input) async {
    final path = input['path'] is String
        ? _knownPath(_textIn(input, 'path'))
        : _ref.read(performerProvider.notifier).scriptPath ??
              (throw const ToolRefusal('no file is open'));
    final note = await _desk.addNote(
      path: path,
      text: _textIn(input, 'text'),
      lines: _linesIn(input),
      replacement: switch (input['replacement']) {
        final String code when code.trim().isNotEmpty => splitLines(
          code.replaceFirst(_lastLineEnd, ''),
        ),
        final String _ => throw const ToolRefusal(
          'to take lines away, replace them together with a line that stays',
        ),
        _ => null,
      },
    );
    _newNotes.add(note.id);
    return 'Noted, its id is ${note.id}.';
  }

  Future<String> _applyNote(Json input) async {
    final note = _noteIn(input);
    if (note.newCode?.isApplied ?? true) {
      throw const ToolRefusal('this note has no new code that is left to write');
    }
    if (_newNotes.contains(note.id)) {
      throw const ToolRefusal('the person has not seen this new code yet, ask before you write it');
    }
    await _desk.turnNewCode(note.id);
    return 'The file has the new code now.';
  }

  Future<String> _undoNote(Json input) async {
    final note = _noteIn(input);
    if (!(note.newCode?.isApplied ?? false)) {
      throw const ToolRefusal('the new code of this note is not in the file');
    }
    await _desk.turnNewCode(note.id);
    return 'The file has its old code again.';
  }

  Future<String> _removeNote(Json input) async {
    await _desk.removeNote(_noteIn(input).id);
    return 'The note is gone.';
  }

  List<Stop> _stopsIn(Json input) => switch (input['stops']) {
    final List<Object?> stops when stops.isNotEmpty => [
      for (final stop in stops)
        _stopIn(stop is Json ? stop : throw const ToolRefusal('a stop is not an object')),
    ],
    _ => throw const ToolRefusal('stops is empty'),
  };

  Stop _stopIn(Json input) {
    final path = _knownPath(_textIn(input, 'path'));
    final lines = _linesIn(input);
    final title = input['title'];
    return Stop(
      path: path,
      title: title is String ? title : path.split('/').last,
      lines: lines == null || lines.endLine > _lineCountOf(path) ? null : lines,
    );
  }

  List<FileEntry> _filesIn(Object? folder) {
    final files = _ref.read(filesProvider);
    if (folder is! String || _wholeProject.hasMatch(folder)) return files;
    final start = folder.endsWith('/') ? folder : '$folder/';
    final inside = files.where((file) => file.path.startsWith(start)).toList();
    return inside.isEmpty ? throw ToolRefusal('the project has no folder $folder') : inside;
  }

  String _knownPath(String path) => _ref.read(filesProvider).any((file) => file.path == path)
      ? path
      : throw ToolRefusal('the project has no file $path');

  int _lineCountOf(String path) =>
      _ref.read(filesProvider).where((file) => file.path == path).firstOrNull?.lineCount ?? 0;

  Note _noteIn(Json input) {
    final id = _textIn(input, 'note');
    return _desk.notes.where((note) => note.id == id).firstOrNull ??
        (throw const ToolRefusal('there is no note with this id'));
  }

  static LineRange? _linesIn(Json input) {
    final start = _numberIn(input, 'start_line');
    if (start == null) return null;
    final end = _numberIn(input, 'end_line') ?? start;
    if (start < 1 || end < start) throw const ToolRefusal('these are not lines');
    return LineRange(start, end);
  }

  static int? _numberIn(Json input, String name) => switch (input[name]) {
    final num value => value.toInt(),
    final String value => int.tryParse(value),
    _ => null,
  };

  static String _textIn(Json input, String name) => switch (input[name]) {
    final String value when value.trim().isNotEmpty => value,
    _ => throw ToolRefusal('$name is missing'),
  };
}
