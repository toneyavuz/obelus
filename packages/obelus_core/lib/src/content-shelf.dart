import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

import 'text-code.dart';

final class ContentShelf {
  const ContentShelf(this.folder);

  final String folder;

  File _fileOf(String hash) => File(p.join(folder, '$hash.gz'));

  Future<void> put(String hash, String text) async {
    final file = _fileOf(hash);
    if (await file.exists()) return;
    await file.parent.create(recursive: true);
    final draft = File('${file.path}.next');
    await draft.writeAsBytes(gzip.encode(utf8.encode(text)), flush: true);
    await draft.rename(file.path);
  }

  Future<String?> read(String hash) async {
    final file = _fileOf(hash);
    return await file.exists() ? decodeText(gzip.decode(await file.readAsBytes())) : null;
  }

  Future<void> keepOnly(Set<String> hashes) async {
    final shelf = Directory(folder);
    if (!await shelf.exists()) return;
    final kept = {for (final hash in hashes) _fileOf(hash).path};
    await for (final file in shelf.list()) {
      if (!kept.contains(file.path)) await file.delete();
    }
  }
}
