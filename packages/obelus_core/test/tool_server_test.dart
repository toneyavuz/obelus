import 'dart:io';

import 'package:obelus_core/obelus_core.dart';
import 'package:test/test.dart';

import 'support/tool_client.dart';

void main() {
  late ToolClient client;
  late List<String?> shown;

  setUp(() async {
    shown = [];
    client = await ToolClient.start(onShow: (folder) async => shown.add(folder));
  });

  tearDown(() => client.close());

  test('shows its window when it is started again, with the folder that was named', () async {
    final again = ObelusClient(client.server.port);
    await again.show();
    await again.show('/shop');
    expect(shown, [null, '/shop']);
  });

  test('does not let another website show what it serves', () async {
    final answer = await client.send('GET', '/data-folder');
    expect(answer.body['folder'], '/data');
    expect(answer.headers.value('cross-origin-resource-policy'), 'same-origin');
  });

  test('refuses a request that another website could make', () async {
    final unmarked = await client.send('POST', '/window', body: {'folder': '/shop'}, headers: {});
    expect(unmarked.status, HttpStatus.forbidden);
    final foreign = await client.send(
      'GET',
      '/data-folder',
      headers: {
        requestHeader: 'test',
        HttpHeaders.hostHeader: 'attacker.example:${client.server.port}',
      },
    );
    expect(foreign.status, HttpStatus.forbidden);
    expect(foreign.body['folder'], isNull);
    expect(shown, isEmpty);
  });

  test('refuses what it does not know', () async {
    expect((await client.send('GET', '/etc/hosts')).status, HttpStatus.badRequest);
  });
}
