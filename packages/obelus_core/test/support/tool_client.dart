import 'dart:convert';
import 'dart:io';

import 'package:obelus_core/obelus_core.dart';

typedef Answer = ({int status, Json body, HttpHeaders headers});

final class ToolClient {
  ToolClient._(this.server);

  final ToolServer server;
  final HttpClient _http = HttpClient();

  static Future<ToolClient> start({
    String dataFolder = '/data',
    ShowWindow onShow = _showNothing,
    ToolDesk tools = const ToolDesk([]),
  }) async =>
      ToolClient._(await ToolServer.start(dataFolder, onShow: onShow, tools: tools, port: 0));

  static Future<void> _showNothing(String? folder) async {}

  Future<HttpClientRequest> open(
    String method,
    String path, {
    Json? body,
    Map<String, String> headers = const {requestHeader: 'test'},
  }) async {
    final request = await _http.open(method, '127.0.0.1', server.port, path);
    headers.forEach(request.headers.set);
    if (body != null) request.add(utf8.encode(jsonEncode(body)));
    return request;
  }

  Future<Answer> send(
    String method,
    String path, {
    Json? body,
    Map<String, String> headers = const {requestHeader: 'test'},
  }) async {
    final request = await open(method, path, body: body, headers: headers);
    final response = await request.close();
    final text = await utf8.decodeStream(response);
    return (
      status: response.statusCode,
      body: jsonDecode(text.trim()) as Json,
      headers: response.headers,
    );
  }

  Future<void> close() async {
    _http.close(force: true);
    await server.close();
  }
}
