import 'package:obelus_core/obelus_core.dart';
import 'package:test/test.dart';

import 'support/tool_client.dart';

ReviewTool tool(String name, Future<String> Function(Json input) run) => ReviewTool(
  name: name,
  description: 'What $name does',
  fields: {'line': numberField('The line'), 'say': textField('The words', isRequired: false)},
  run: run,
);

final desk = ToolDesk([
  tool('show', (input) async => 'line ${input['line']}'),
  tool('refuse', (_) async => throw const ToolRefusal('there is no such line')),
  tool('break', (_) async => throw const FormatException('broken')),
]);

Json request(String method, [Json? parameters]) => {
  'jsonrpc': '2.0',
  'id': 7,
  'method': method,
  'params': ?parameters,
};

void main() {
  Future<Json> call(String name) async {
    final answer = await desk.answer(
      request('tools/call', {
        'name': name,
        'arguments': {'line': 4},
      }),
    );
    return answer!['result']! as Json;
  }

  test('speaks the version that Claude asks for', () async {
    final answer = await desk.answer(request('initialize', {'protocolVersion': '2025-11-25'}));
    expect(answer, containsPair('id', 7));
    expect(answer!['result'], containsPair('protocolVersion', '2025-11-25'));
  });

  test('describes its tools with the fields they need', () async {
    final answer = await desk.answer(request('tools/list'));
    final tools = (answer!['result']! as Json)['tools']! as List<Object?>;
    expect(tools.first, {
      'name': 'show',
      'description': 'What show does',
      'inputSchema': {
        'type': 'object',
        'properties': {
          'line': {'type': 'integer', 'description': 'The line'},
          'say': {'type': 'string', 'description': 'The words'},
        },
        'required': ['line'],
      },
    });
  });

  test('runs a tool and tells Claude when it refused or broke', () async {
    expect(await call('show'), {
      'content': [
        {'type': 'text', 'text': 'line 4'},
      ],
      'isError': false,
    });
    expect(await call('refuse'), containsPair('isError', true));
    expect(await call('break'), containsPair('isError', true));
    expect(await call('unknown'), containsPair('isError', true));
  });

  test('does not answer what is only an announcement', () async {
    expect(await desk.answer({'jsonrpc': '2.0', 'method': 'notifications/initialized'}), isNull);
  });

  test('is open only to the Claude that Obelus started', () async {
    final client = await ToolClient.start(tools: desk);
    final stranger = await client.send('POST', '/tool', body: request('tools/list'));
    expect(stranger.status, 403);
    final own = await client.send(
      'POST',
      '/tool',
      body: request('tools/list'),
      headers: client.server.toolAccess.headers,
    );
    expect((own.body['result']! as Json)['tools'], hasLength(3));
    await client.close();
  });
}
