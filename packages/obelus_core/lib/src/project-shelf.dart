import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

import 'content-hash.dart';
import 'data-folder-hold.dart';
import 'desk.dart';
import 'failure.dart';
import 'git.dart';
import 'json-file.dart';
import 'project-info.dart';
import 'review-store.dart';

const _idHashLength = 6;

final _notInId = RegExp('[^a-z0-9]+');
final _idBorder = RegExp(r'^-|-$');

String _idOf(String root) {
  final name = p.basename(root).toLowerCase().replaceAll(_notInId, '-').replaceAll(_idBorder, '');
  final hash = contentHash(utf8.encode(root)).substring(0, _idHashLength);
  return '${name.isEmpty ? 'project' : name}-$hash';
}

Future<ProjectInfo> projectAt(String folder) async {
  final root = await projectRootOf(folder);
  return ProjectInfo(id: _idOf(root), name: p.basename(root), root: root);
}

bool isProject(String folder) => Directory(folder).existsSync();

final class ProjectShelf {
  ProjectShelf._(this.dataFolder, this._hold)
    : _file = JsonFile(p.join(dataFolder, 'projects.json'));

  final String dataFolder;
  final DataFolderHold _hold;
  final JsonFile _file;
  final Map<String, Desk> _desks = {};
  final StreamController<void> _changes = StreamController.broadcast(sync: true);
  List<ProjectInfo> _projects = [];

  static Future<ProjectShelf> open(String dataFolder) async {
    final shelf = ProjectShelf._(dataFolder, await DataFolderHold.take(dataFolder));
    if (await shelf._file.read() case final List<Object?> stored) {
      shelf._projects = stored.map(_readProject).toList();
    }
    return shelf;
  }

  Stream<void> get changes => _changes.stream;

  List<ProjectInfo> get projects => List.unmodifiable(_projects);

  Future<ProjectInfo> add(String folder) async {
    final project = await projectAt(folder);
    await _putFirst(project);
    return project;
  }

  Future<void> remember(String id) => _putFirst(_projectOf(id));

  Future<Desk> use(String id) async {
    final project = _projectOf(id);
    if (!isProject(project.root)) throw const ObelusFailure(FailureCode.projectGone);
    final desk = _desks[id] ??= Desk(
      project: project,
      store: await _storeOf(project),
      contents: contentShelfOf(dataFolder, project.id),
    );
    await desk.open();
    return desk;
  }

  Future<void> forget(String id) async {
    await _desks.remove(id)?.close();
    _projects = _projects.where((project) => project.id != id).toList();
    await _save();
  }

  Future<void> close() async {
    for (final desk in _desks.values) {
      await desk.close();
    }
    await _hold.release();
  }

  ProjectInfo _projectOf(String id) => _projects.firstWhere(
    (project) => project.id == id,
    orElse: () => throw const ObelusFailure(FailureCode.projectNotFound),
  );

  Future<ReviewStore> _storeOf(ProjectInfo project) async {
    try {
      return await ReviewStore.open(recordFileOf(dataFolder, project.id));
    } on FormatException {
      throw const ObelusFailure(FailureCode.recordBroken);
    }
  }

  Future<void> _putFirst(ProjectInfo project) async {
    if (_projects.firstOrNull?.id == project.id) return;
    _projects = [project, ..._projects.where((other) => other.id != project.id)];
    await _save();
  }

  Future<void> _save() async {
    _changes.add(null);
    await _file.write(
      () => [
        for (final ProjectInfo(:id, :name, :root) in _projects)
          {'id': id, 'name': name, 'root': root},
      ],
    );
  }

  static ProjectInfo _readProject(Object? value) => switch (value) {
    {'id': final String id, 'name': final String name, 'root': final String root} => ProjectInfo(
      id: id,
      name: name,
      root: root,
    ),
    _ => throw const FormatException('the project list cannot be read'),
  };
}
