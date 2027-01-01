import 'json-file.dart';

typedef ToolField = ({Json schema, bool isRequired});

ToolField textField(String description, {bool isRequired = true}) =>
    (schema: {'type': 'string', 'description': description}, isRequired: isRequired);

ToolField numberField(String description, {bool isRequired = true}) =>
    (schema: {'type': 'integer', 'description': description}, isRequired: isRequired);

ToolField listField(String description, {Map<String, ToolField>? of, bool isRequired = true}) => (
  schema: {
    'type': 'array',
    'description': description,
    'items': of == null ? {'type': 'string'} : _objectOf(of),
  },
  isRequired: isRequired,
);

Json _objectOf(Map<String, ToolField> fields) => {
  'type': 'object',
  'properties': {
    for (final MapEntry(key: name, value: field) in fields.entries) name: field.schema,
  },
  'required': [
    for (final MapEntry(key: name, value: field) in fields.entries)
      if (field.isRequired) name,
  ],
};

final class ToolRefusal implements Exception {
  const ToolRefusal(this.reason);

  final String reason;
}

final class ReviewTool {
  const ReviewTool({
    required this.name,
    required this.description,
    required this.run,
    this.fields = const {},
  });

  final String name;
  final String description;
  final Map<String, ToolField> fields;
  final Future<String> Function(Json input) run;

  Json get _definition => {
    'name': name,
    'description': description,
    'inputSchema': _objectOf(fields),
  };
}

final class ToolDesk {
  const ToolDesk(this.tools);

  static const _unknownMethod = -32601;
  static const _latestProtocol = '2025-06-18';

  final List<ReviewTool> tools;

  List<Json> get definitions => [for (final tool in tools) tool._definition];

  Future<Json?> answer(Json request) async {
    final id = request['id'];
    if (id == null) return null;
    final parameters = request['params'];
    final fields = parameters is Json ? parameters : const <String, Object?>{};
    return switch (request['method']) {
      'initialize' => _reply(id, {
        'protocolVersion': fields['protocolVersion'] ?? _latestProtocol,
        'capabilities': {'tools': const <String, Object?>{}},
        'serverInfo': {'name': 'obelus', 'version': '1'},
      }),
      'ping' => _reply(id, const {}),
      'tools/list' => _reply(id, {'tools': definitions}),
      'tools/call' => _reply(id, await _call(fields)),
      _ => {
        'jsonrpc': '2.0',
        'id': id,
        'error': {'code': _unknownMethod, 'message': 'unknown method'},
      },
    };
  }

  Future<Json> _call(Json fields) async {
    final tool = tools.where((tool) => tool.name == fields['name']).firstOrNull;
    if (tool == null) return _result('there is no such tool', isError: true);
    final input = fields['arguments'];
    try {
      return _result(await tool.run(input is Json ? input : const {}));
    } on ToolRefusal catch (refusal) {
      return _result(refusal.reason, isError: true);
    } on Object catch (error) {
      return _result('$error', isError: true);
    }
  }

  static Json _reply(Object id, Json result) => {'jsonrpc': '2.0', 'id': id, 'result': result};

  static Json _result(String text, {bool isError = false}) => {
    'content': [
      {'type': 'text', 'text': text},
    ],
    'isError': isError,
  };
}
