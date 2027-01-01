import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'json-file.dart';

final class RpcFailure implements Exception {
  const RpcFailure(this.message, {this.data});

  final String message;
  final Object? data;

  @override
  String toString() => message;
}

typedef RpcCall = ({Object? id, String method, Json parameters});

final class RpcProcess {
  RpcProcess(this._process) {
    _process.stdin.done.ignore();
    _problems = _process.stderr.transform(const Utf8Decoder(allowMalformed: true)).join();
    _process.stdout
        .transform(const Utf8Decoder(allowMalformed: true))
        .transform(const LineSplitter())
        .listen(_take, onDone: () => unawaited(_finish()));
  }

  final Process _process;
  // An answer ends the turn, so the calls that came before it must be heard before it.
  final _calls = StreamController<RpcCall>(sync: true);
  final Map<int, Completer<Json>> _asked = {};
  late final Future<String> _problems;
  int _requests = 0;
  RpcFailure? _end;

  Stream<RpcCall> get calls => _calls.stream;

  Future<Json> request(String method, [Json parameters = const {}]) {
    if (_end case final end?) return Future.error(end);
    final id = _requests++;
    final answer = _asked[id] = Completer<Json>();
    _send({'id': id, 'method': method, 'params': parameters});
    return answer.future;
  }

  void notify(String method, [Json parameters = const {}]) =>
      _send({'method': method, 'params': parameters});

  void answer(Object id, Json result) => _send({'id': id, 'result': result});

  void refuse(Object id) => _send({
    'id': id,
    'error': {'code': -32601, 'message': 'Obelus does not offer this'},
  });

  void close() => _process.kill();

  void _send(Json message) => _process.stdin.writeln(jsonEncode({'jsonrpc': '2.0', ...message}));

  void _take(String line) {
    final Object? message;
    try {
      message = jsonDecode(line);
    } on FormatException {
      return;
    }
    switch (message) {
      case {'method': final String method}:
        final parameters = message['params'];
        _calls.add((
          id: message['id'],
          method: method,
          parameters: parameters is Json ? parameters : const {},
        ));
      case {'id': final int id, 'error': final Json error}:
        _asked.remove(id)?.completeError(RpcFailure('${error['message']}', data: error['data']));
      case {'id': final int id}:
        final result = message['result'];
        _asked.remove(id)?.complete(result is Json ? result : const {});
    }
  }

  Future<void> _finish() async {
    final end = _end = RpcFailure((await _problems).trim());
    for (final answer in _asked.values) {
      answer.completeError(end);
    }
    _asked.clear();
    _calls.addError(end);
    await _calls.close();
  }
}
