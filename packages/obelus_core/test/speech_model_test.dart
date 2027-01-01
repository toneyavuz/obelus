import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:obelus_core/obelus_core.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

import 'support/project_fixture.dart';

typedef Reply = Future<void> Function(String name, HttpResponse response);

final content = {'voice.bin': '{"layers":32}', 'whisper.bin': 'weights' * 20000};
final total = content.values.fold(0, (sum, text) => sum + text.length);

Future<void> sendWhole(String name, HttpResponse response) async {
  response.write(content[name]);
  await response.close();
}

void main() {
  late String root;
  late String folder;
  late HttpServer source;
  late List<ModelFile> files;
  late List<String> asked;
  late Reply reply;

  setUp(() async {
    root = await createTemporaryFolder('speech-model-');
    folder = p.join(root, 'speech-model');
    asked = [];
    reply = sendWhole;
    source = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    source.listen((request) {
      final name = request.uri.pathSegments.single;
      asked.add(name);
      reply(name, request.response).ignore();
    });
    files = [
      for (final MapEntry(key: name, value: text) in content.entries)
        ModelFile(
          url: 'http://127.0.0.1:${source.port}/$name',
          bytes: text.length,
          sha256: sha256.convert(utf8.encode(text)).toString(),
        ),
    ];
  });

  tearDown(() async {
    await source.close(force: true);
    await Directory(root).delete(recursive: true);
  });

  bool hasFailed(SpeechModel model) => switch (model.state) {
    ModelAbsent(:final hasFailed) => hasFailed,
    _ => false,
  };

  test('is absent until it is asked for, then tells how far it is and becomes ready', () async {
    final model = SpeechModel(folder, files: files);
    final states = <SpeechModelState>[];
    model.changes.listen(states.add);
    expect(model.state, isA<ModelAbsent>());
    expect(model.totalBytes, total);
    expect(asked, isEmpty);

    await model.download();
    expect(states.first, isA<ModelDownloading>().having((it) => it.receivedBytes, 'bytes', 0));
    expect(states.last, isA<ModelReady>());
    expect(await File(model.pathOf(files.first)).readAsString(), content['voice.bin']);
    expect(SpeechModel(folder, files: files).state, isA<ModelReady>());
  });

  test('refuses content that is not what it should be, and keeps nothing of it', () async {
    reply = (name, response) async {
      if (name == 'voice.bin') return sendWhole(name, response);
      response.write('something else');
      await response.close();
    };
    final model = SpeechModel(folder, files: files);
    await model.download();
    expect(hasFailed(model), isTrue);
    expect(Directory(folder).listSync().map((it) => it.path), [model.pathOf(files.first)]);
  });

  test('goes on with the missing files after the connection was lost', () async {
    reply = (name, response) async {
      if (name == 'voice.bin') return sendWhole(name, response);
      final socket = await response.detachSocket(writeHeaders: false);
      socket.write('HTTP/1.1 200 OK\r\ncontent-length: 140000\r\n\r\nweights');
      await socket.flush();
      socket.destroy();
    };
    final model = SpeechModel(folder, files: files);
    await model.download();
    expect(hasFailed(model), isTrue);

    asked.clear();
    reply = sendWhole;
    await model.download();
    expect(model.state, isA<ModelReady>());
    expect(asked, ['whisper.bin']);
  });

  test('stops in the middle of a file and leaves nothing behind', () async {
    reply = (name, response) async {
      if (name == 'voice.bin') return sendWhole(name, response);
      response.write('weights');
      await response.flush();
    };
    final model = SpeechModel(folder, files: files);
    final downloading = model.download();
    await until(() => asked.contains('whisper.bin'));
    await model.remove();
    await downloading;
    expect(model.state, isA<ModelAbsent>());
    expect(hasFailed(model), isFalse);
    expect(Directory(folder).existsSync(), isFalse);
  });

  test('can be stopped before it has begun', () async {
    final model = SpeechModel(folder, files: files);
    final downloading = model.download();
    await model.remove();
    await downloading;
    expect(model.state, isA<ModelAbsent>());
    expect(Directory(folder).existsSync(), isFalse);
    await model.download();
    expect(model.state, isA<ModelReady>());
  });
}
