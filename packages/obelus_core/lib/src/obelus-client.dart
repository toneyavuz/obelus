import 'dart:convert';
import 'dart:io';

import 'tool-server.dart';
import 'failure.dart';
import 'json-file.dart';

const _replyTime = Duration(seconds: 2);
const _startTime = Duration(seconds: 20);
const _askAgain = Duration(milliseconds: 200);

final class ObelusClient {
  const ObelusClient(this.port);

  final int port;

  static Future<ObelusClient?> findRunning(String dataFolder) async {
    final Object? record;
    try {
      record = await serverRecordIn(dataFolder).read();
    } on FormatException {
      return null;
    }
    if (record case {'port': final int port}) {
      final client = ObelusClient(port);
      try {
        final held = await client.send('GET', 'data-folder').timeout(_replyTime);
        return held['folder'] == dataFolder ? client : null;
      } on Exception {
        return null;
      }
    }
    return null;
  }

  static Future<ObelusClient?> waitForRunning(String dataFolder) async {
    final waiting = Stopwatch()..start();
    while (waiting.elapsed < _startTime) {
      final client = await findRunning(dataFolder);
      if (client != null) return client;
      await Future<void>.delayed(_askAgain);
    }
    return null;
  }

  Future<void> show([String? folder]) => send('POST', 'window', {'folder': folder});

  Future<Json> send(String method, String path, [Json? body]) async {
    final http = HttpClient();
    try {
      final request = await http.open(method, InternetAddress.loopbackIPv4.address, port, path);
      request.headers
        ..set(requestHeader, 'cli')
        ..contentType = ContentType.json;
      if (body != null) request.write(jsonEncode(body));
      final response = await request.close();
      final answer = jsonDecode((await utf8.decodeStream(response)).trim());
      if (answer is! Json) throw const FormatException('Obelus answered something unexpected');
      final error = answer['error'];
      if (error is String) {
        throw ObelusFailure(FailureCode.values.asNameMap()[error] ?? FailureCode.invalidRequest);
      }
      return answer;
    } finally {
      http.close(force: true);
    }
  }
}
