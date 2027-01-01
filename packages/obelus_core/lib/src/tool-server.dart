import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:path/path.dart' as p;

import 'conversation.dart';
import 'failure.dart';
import 'json-file.dart';
import 'review-tool.dart';

const defaultPort = 4310;
const requestHeader = 'x-obelus';

const _bodyLimit = 1024 * 1024;

typedef ShowWindow = Future<void> Function(String? folder);

final class ToolServer {
  ToolServer._(this._server, this._dataFolder, this._onShow, this._tools);

  final HttpServer _server;
  final String _dataFolder;
  final ShowWindow _onShow;
  final ToolDesk _tools;
  final String _toolKey = _newKey();

  int get port => _server.port;

  ToolAccess get toolAccess => (
    address: 'http://127.0.0.1:$port/tool',
    headers: {requestHeader: _toolKey},
    definitions: _tools.definitions,
  );

  static Future<ToolServer> start(
    String dataFolder, {
    required ShowWindow onShow,
    ToolDesk tools = const ToolDesk([]),
    int port = defaultPort,
  }) async {
    final server = ToolServer._(
      await HttpServer.bind(InternetAddress.loopbackIPv4, port),
      dataFolder,
      onShow,
      tools,
    );
    server._server.listen((request) => unawaited(server._serve(request)));
    return server;
  }

  Future<void> close() => _server.close(force: true);

  Future<void> _serve(HttpRequest request) async {
    request.response.headers.set('cross-origin-resource-policy', 'same-origin');
    try {
      _assertLocal(request);
      final answer = await _answer(request);
      await _send(request.response, answer == null ? HttpStatus.accepted : HttpStatus.ok, answer);
    } on ObelusFailure catch (failure) {
      final status = failure.code == FailureCode.foreignRequest
          ? HttpStatus.forbidden
          : HttpStatus.badRequest;
      await _send(request.response, status, {'error': failure.code.name});
    } on FormatException {
      await _send(request.response, HttpStatus.badRequest, {
        'error': FailureCode.invalidRequest.name,
      });
    }
  }

  void _assertLocal(HttpRequest request) {
    final host = request.headers.value(HttpHeaders.hostHeader);
    final isLocal = host == 'localhost:$port' || host == '127.0.0.1:$port';
    if (!isLocal || request.headers.value(requestHeader) == null) {
      throw const ObelusFailure(FailureCode.foreignRequest);
    }
  }

  Future<Object?> _answer(HttpRequest request) async {
    switch ((request.method, request.uri.pathSegments)) {
      case ('GET', ['data-folder']):
        return {'folder': _dataFolder};
      case ('POST', ['window']):
        final folder = (await _fields(request))['folder'];
        await _onShow(folder is String ? folder : null);
        return const <String, Object?>{};
      case ('POST', ['tool']):
        if (request.headers.value(requestHeader) != _toolKey) {
          throw const ObelusFailure(FailureCode.foreignRequest);
        }
        return _tools.answer(await _fields(request));
      default:
        throw const ObelusFailure(FailureCode.invalidRequest);
    }
  }

  static Future<Json> _fields(HttpRequest request) async {
    final bytes = <int>[];
    await for (final part in request) {
      bytes.addAll(part);
      if (bytes.length > _bodyLimit) throw const FormatException('the request is too long');
    }
    final body = jsonDecode(bytes.isEmpty ? '{}' : utf8.decode(bytes));
    return body is Json ? body : throw const FormatException('the request is not an object');
  }

  static String _newKey() {
    final random = Random.secure();
    return base64Url.encode(List.generate(24, (_) => random.nextInt(256)));
  }

  static Future<void> _send(HttpResponse response, int status, Object? answer) async {
    response.statusCode = status;
    if (answer != null) {
      response
        ..headers.contentType = ContentType.json
        ..write(jsonEncode(answer));
    }
    await response.close();
  }
}

JsonFile serverRecordIn(String dataFolder) => JsonFile(p.join(dataFolder, 'server.json'));

Future<ToolServer> startToolServer(
  String dataFolder, {
  required ShowWindow onShow,
  required ToolDesk tools,
}) async {
  ToolServer server;
  try {
    server = await ToolServer.start(dataFolder, onShow: onShow, tools: tools);
  } on SocketException {
    server = await ToolServer.start(dataFolder, onShow: onShow, tools: tools, port: 0);
  }
  await serverRecordIn(dataFolder).write(() => {'port': server.port});
  return server;
}
