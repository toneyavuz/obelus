import 'dart:convert';
import 'dart:io';

typedef Json = Map<String, Object?>;

const _layout = JsonEncoder.withIndent('  ');

final class JsonFile {
  JsonFile(this.path);

  final String path;
  Future<void> _writing = Future.value();

  Future<Object?> read() async {
    final file = File(path);
    if (!await file.exists()) return null;
    return jsonDecode(await file.readAsString());
  }

  Future<void> write(Object? Function() content) {
    final writing = _writing.then((_) => _replace(content()));
    _writing = writing.catchError((Object _) {});
    return writing;
  }

  Future<void> finish() => _writing;

  Future<void> _replace(Object? content) async {
    final file = File(path);
    await file.parent.create(recursive: true);
    final draft = File('$path.next');
    await draft.writeAsString('${_layout.convert(content)}\n', flush: true);
    await draft.rename(path);
  }
}
