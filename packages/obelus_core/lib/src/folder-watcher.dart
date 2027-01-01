import 'dart:async';
import 'dart:io';

import 'package:path/path.dart' as p;

final class FolderWatcher {
  FolderWatcher(this.root);

  final String root;
  final StreamController<String> _changes = StreamController();
  final Map<String, StreamSubscription<FileSystemEvent>> _watched = {};

  static final _watchesDeep = Platform.isMacOS || Platform.isWindows;

  Stream<String> get changes => _changes.stream;

  Future<void> cover(Iterable<String> files) async {
    if (_watchesDeep) {
      _watched[''] ??= _listen('', isDeep: true);
      return;
    }
    final folders = {'', '.git', p.join('.git', 'logs')};
    for (final file in files) {
      for (var folder = p.dirname(file); folder != '.'; folder = p.dirname(folder)) {
        if (!folders.add(folder)) break;
      }
    }
    for (final gone in _watched.keys.toSet().difference(folders)) {
      await _watched.remove(gone)?.cancel();
    }
    final appeared = [
      for (final folder in folders.difference(_watched.keys.toSet()))
        if (Directory(p.join(root, folder)).existsSync()) folder,
    ];
    for (final folder in appeared) {
      _watched[folder] = _listen(folder);
    }
    if (appeared.isNotEmpty) _changes.add('');
  }

  Future<void> close() async {
    await Future.wait([for (final watching in _watched.values) watching.cancel()]);
    _watched.clear();
    await _changes.close();
  }

  StreamSubscription<FileSystemEvent> _listen(String folder, {bool isDeep = false}) =>
      Directory(p.join(root, folder))
          .watch(recursive: isDeep)
          .listen(
            (event) => _changes.add(p.split(p.relative(event.path, from: root)).join('/')),
            onError: (Object _) => _watched.remove(folder),
            onDone: () => _watched.remove(folder),
          );
}
