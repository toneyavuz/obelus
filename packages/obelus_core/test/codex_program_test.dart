@TestOn('!windows')
library;

import 'dart:io';

import 'package:obelus_core/obelus_core.dart';
import 'package:test/test.dart';

import 'support/project_fixture.dart';
import 'support/scripted_program.dart';

final beginning = [
  answering(0, const {}),
  hearing,
  answering(1, const {
    'config': {
      'mcp_servers': {
        'canva': {'url': 'https://canva'},
      },
    },
  }),
  answering(2, const {
    'thread': {'id': 'thread-1'},
  }),
];

final turnBegins = answering(3, const {
  'turn': {'id': 'turn-1'},
});

String event(String method, Object parameters) => saying({'method': method, 'params': parameters});

String word(String text) => event('item/agentMessage/delta', {'delta': text});

String turnEnds(String status, [Object? error]) => event('turn/completed', {
  'turn': {'status': status, 'error': error},
});

Map<String, Object?> window(num percent) => {'usedPercent': percent, 'resetsAt': 1798311000};

void main() {
  late String folder;
  late ScriptedProgram codex;

  setUp(() async {
    folder = await createTemporaryFolder('codex-');
    codex = ScriptedProgram(folder);
  });

  tearDown(() => Directory(folder).delete(recursive: true));

  Future<Conversation> start(List<String> script) =>
      codex.start(Assistant.codex, [...beginning, ...script]);

  test('begins a talk that can only read and has no tools but the ones of Obelus', () async {
    final conversation = await start(const []);
    await told(conversation);
    final started = (await codex.heard()).last['params']! as Json;
    expect(started, containsPair('sandbox', 'read-only'));
    expect(started, containsPair('approvalPolicy', 'never'));
    expect(started, containsPair('modelProvider', 'openai'));
    expect(started, containsPair('baseInstructions', 'Talk.'));
    expect((started['config']! as Json)['mcp_servers'], {
      'canva': {'enabled': false},
      'obelus': {
        'enabled': true,
        'url': 'http://127.0.0.1:1/tool',
        'http_headers': {'x-obelus': 'key'},
        'default_tools_approval_mode': 'approve',
      },
    });
  });

  test('tells the words as they come, and leaves out everything else', () async {
    final conversation = await start([
      turnBegins,
      event('item/completed', {
        'item': {'type': 'commandExecution'},
      }),
      word('Kapanış '),
      word('burada.'),
      event('item/completed', {
        'item': {'type': 'agentMessage'},
      }),
      turnEnds('completed'),
    ]);
    conversation
      ..useModel('deep')
      ..ask('nerede?');
    expect(await told(conversation), [
      'said Kapanış ',
      'said burada.',
      'paragraph',
      'turn well',
      'left ',
    ]);
    final asked = (await codex.heard()).last['params']! as Json;
    expect(asked['model'], 'deep');
    expect(asked['input'], [
      {'type': 'text', 'text': 'nerede?'},
    ]);
  });

  test('stops the answer it is giving', () async {
    final conversation = await start([turnBegins, hearing, turnEnds('interrupted')]);
    conversation
      ..ask('nerede?')
      ..interrupt();
    expect(await told(conversation), ['turn well', 'left ']);
    final stopped = (await codex.heard()).last;
    expect(stopped['method'], 'turn/interrupt');
    expect(stopped['params'], {'threadId': 'thread-1', 'turnId': 'turn-1'});
  });

  test('tells why a turn failed', () async {
    final conversation = await start([
      turnBegins,
      turnEnds('failed', {'message': 'Not logged in', 'codexErrorInfo': 'unauthorized'}),
      turnEnds('failed', {'message': 'Used up', 'codexErrorInfo': 'usageLimitExceeded'}),
      'echo "out of memory" >&2',
    ]);
    conversation.ask('nerede?');
    expect(await told(conversation), [
      'turn Not logged in',
      'limited until null',
      'left out of memory',
    ]);
  });

  test('stops at a full limit, before credits are used', () async {
    final conversation = await start([
      for (final percent in [99, 100])
        event('account/rateLimits/updated', {
          'rateLimits': {
            'primary': window(percent),
            'secondary': window(12),
            'credits': {'hasCredits': true},
          },
        }),
    ]);
    expect(await told(conversation), ['limited until 2026-12-26T18:50:00.000Z', 'left ']);
  });

  test('knows the limit before a question', () async {
    Future<LimitReached?> limit(Object answer) async {
      final conversation = await start([answering(3, answer)]);
      final reading = conversation.readLimit();
      await told(conversation);
      return reading;
    }

    Map<String, Object?> usage(num percent, {bool? isAllowed = true}) => {
      'ordinaryUsageAllowed': isAllowed,
      'rateLimits': {'primary': window(percent), 'secondary': null},
    };
    expect(await limit(usage(40)), isNull);
    expect((await limit(usage(100)))!.resetsAt, DateTime.utc(2026, 12, 26, 18, 50).toLocal());
    expect(await limit(usage(40, isAllowed: false)), isNotNull);
  });

  test('does not guess when it cannot read the limit', () async {
    final conversation = await start([
      hearing,
      saying({
        'id': 3,
        'error': {'message': 'no network'},
      }),
    ]);
    await expectLater(conversation.readLimit(), throwsA(isA<Exception>()));
  });

  test('answers nothing for ever once the program has ended', () async {
    final conversation = await start(const []);
    await told(conversation);
    await expectLater(conversation.readLimit(), throwsA(isA<Exception>()));
  });

  test('knows whether a plan or a key would pay, and which models there are', () async {
    Future<Login> login(Object? account) async => Assistant.codex.program.readLogin(
      await codex.write([
        answering(0, const {}),
        hearing,
        answering(1, {'account': account}),
      ]),
    );
    final plan = await login({'type': 'chatgpt', 'planType': 'plus'});
    expect((plan as PlanLogin).plan, 'ChatGPT Plus');
    expect(
      await login({'type': 'chatgpt', 'planType': 'self_serve_business_usage_based'}),
      isA<PaidLogin>(),
    );
    expect(await login({'type': 'apiKey'}), isA<PaidLogin>());
    expect(await login(null), isA<NoLogin>());

    final models = await Assistant.codex.program.readModels(
      await codex.write([
        answering(0, const {}),
        hearing,
        answering(1, {
          'data': [
            {'id': 'old', 'displayName': 'GPT-6-Sol', 'isDefault': false, 'hidden': false},
            {'id': 'new', 'displayName': 'GPT-6.1 Terra', 'isDefault': true, 'hidden': false},
            {'id': 'inner', 'displayName': 'Inner', 'isDefault': false, 'hidden': true},
          ],
        }),
      ]),
    );
    expect(models, [(id: 'new', name: 'GPT 6.1 Terra'), (id: 'old', name: 'GPT 6 Sol')]);
  });

  test('hands Codex no key, but its own folder', () {
    final environment = environmentFor(Assistant.codex.program, '/opt/codex', const {
      'PATH': '/bin',
      'OPENAI_API_KEY': 'key',
      'CODEX_API_KEY': 'key',
      'CODEX_HOME': '/home/ada/.codex',
    });
    expect(environment, {'PATH': '/opt:/bin', 'CODEX_HOME': '/home/ada/.codex'});
  });
}
