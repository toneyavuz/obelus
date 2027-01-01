import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:math';
import 'dart:typed_data';

import 'package:collection/collection.dart';
import 'package:path/path.dart' as p;

import 'content-hash.dart';
import 'declared-generated.dart';
import 'failure.dart';
import 'file-kind.dart';
import 'folder-watcher.dart';
import 'git.dart';
import 'project-file.dart';
import 'reading-order.dart';
import 'text-code.dart';

const _headBytes = 8000;
const _readBatch = 64;
const _newline = 0x0a;
const _builtFolders = ['node_modules', '.dart_tool', '.venv', 'venv', 'Pods', 'build', 'dist'];
const _settling = Duration(milliseconds: 250);

final _unwatched = RegExp(r'(^|/)node_modules/|^\.git/(?!index$|HEAD$|logs/HEAD$)');

final class _CachedEntry {
  const _CachedEntry(this.stamp, this.entry);

  final String stamp;
  final FileEntry entry;
}

typedef _Cache = Map<String, _CachedEntry>;

int _countLines(Uint8List content) {
  if (content.isEmpty) return 0;
  var count = content.last == _newline ? 0 : 1;
  for (final byte in content) {
    if (byte == _newline) count++;
  }
  return count;
}

FileEntry _describe(String path, Uint8List content, bool isDeclaredGenerated) {
  final head = Uint8List.sublistView(content, 0, min(content.length, _headBytes));
  final lineCount = _countLines(content);
  final isBinary = head.contains(0);
  final kind = fileKindOf(
    path: path,
    isBinary: isBinary,
    lineCount: lineCount,
    head: isBinary ? '' : utf8.decode(head, allowMalformed: true),
  );
  return FileEntry(
    path: path,
    kind: isDeclaredGenerated && kind == FileKind.text ? FileKind.generated : kind,
    hash: contentHash(content),
    lineCount: lineCount,
  );
}

Future<_CachedEntry?> _load(String root, String path, bool isGenerated, _Cache known) async {
  final file = File(p.join(root, path));
  final stats = await FileStat.stat(file.path);
  if (await FileSystemEntity.isLink(file.path)) return null;
  if (stats.type != FileSystemEntityType.file) return null;
  final stamp = '${stats.modified.microsecondsSinceEpoch}:${stats.size}:$isGenerated';
  final cached = known[path];
  if (cached != null && cached.stamp == stamp) return cached;
  try {
    return _CachedEntry(stamp, _describe(path, await file.readAsBytes(), isGenerated));
  } on FileSystemException {
    return null;
  }
}

Future<String> _listFiles(String root) async {
  const listing = ['ls-files', '-z', '--others', '--exclude-standard'];
  if (FileSystemEntity.typeSync(p.join(root, '.git')) != FileSystemEntityType.notFound) {
    return Git(root).read([...listing, '--cached']);
  }
  final empty = await Directory.systemTemp.createTemp('obelus-list-');
  try {
    await Git(empty.path).read(['init', '--quiet']);
    final git = Git(
      root,
      options: ['--git-dir=${p.join(empty.path, '.git')}', '--work-tree=$root'],
    );
    return await git.read([...listing, for (final name in _builtFolders) '--exclude=$name/']);
  } finally {
    await empty.delete(recursive: true);
  }
}

Future<_Cache> _readAll(String root, _Cache known) async {
  final output = await _listFiles(root);
  final paths = sortForReading(output.split('\x00').where((path) => path.isNotEmpty));
  final generated = await findDeclaredGenerated(root, paths);
  final next = <String, _CachedEntry>{};
  for (final batch in paths.slices(_readBatch)) {
    final entries = await Future.wait([
      for (final path in batch) _load(root, path, generated.contains(path), known),
    ]);
    for (final (index, entry) in entries.indexed) {
      if (entry != null) next[batch[index]] = entry;
    }
  }
  return next;
}

final class Repository {
  Repository(this.root);

  final String root;
  _Cache _cache = {};
  FolderWatcher? _watcher;
  Future<void> _refreshing = Future.value();

  List<FileEntry> get files => [for (final cached in _cache.values) cached.entry];

  bool has(String path) => _cache.containsKey(path);

  Future<FileContent> read(String path) async {
    if (!has(path)) throw const ObelusFailure(FailureCode.fileNotFound);
    final content = await File(p.join(root, path)).readAsBytes();
    return FileContent(path: path, hash: contentHash(content), text: decodeText(content));
  }

  Future<void> write(String path, String text) async {
    if (!has(path)) throw const ObelusFailure(FailureCode.fileNotFound);
    await File(p.join(root, path)).writeAsString(text, flush: true);
  }

  Future<bool> refresh() {
    final completer = Completer<bool>();
    _refreshing = _refreshing.then((_) async {
      try {
        completer.complete(await _refreshNow());
      } on Object catch (error, trace) {
        completer.completeError(error, trace);
      }
    });
    return completer.future;
  }

  Future<void> watch(Future<void> Function() onSettled) async {
    final watcher = _watcher = FolderWatcher(root);
    Timer? timer;
    watcher.changes.listen((path) {
      if (_unwatched.hasMatch(path)) return;
      timer?.cancel();
      timer = Timer(_settling, () => unawaited(onSettled()));
    }, onDone: () => timer?.cancel());
    await watcher.cover(_cache.keys);
  }

  Future<void> stopWatching() async {
    await _watcher?.close();
    _watcher = null;
  }

  Future<bool> _refreshNow() async {
    final folder = root;
    final known = _cache;
    final next = await Isolate.run(() => _readAll(folder, known));
    _cache = next;
    await _watcher?.cover(next.keys);
    return !_isSameContent(known, next);
  }

  static bool _isSameContent(_Cache left, _Cache right) =>
      left.length == right.length &&
      right.entries.every(
        (item) => left[item.key]?.entry.hasSameContent(item.value.entry) ?? false,
      );
}
