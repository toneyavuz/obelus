@TestOn('!windows')
library;

import 'dart:convert';
import 'dart:io';

import 'package:obelus_core/obelus_core.dart';
import 'package:test/test.dart';

import 'support/project_fixture.dart';
import 'support/scripted_program.dart';

String usage(double? remaining) =>
    '''
if [ "\$1" = usage ]; then
${saying({
      'command': {
        'data': {
          'groups': [
            {
              'buckets': [
                {'id': 'gemini-weekly', 'remaining_fraction': 0.4, 'reset_time': '2027-01-05T14:44:47Z'},
                {'id': 'gemini-5h', 'remaining_fraction': ?remaining, 'reset_time': '2026-12-29T19:44:47Z'},
              ],
            },
            {
              'buckets': [
                {'id': '3p-weekly', 'remaining_fraction': 0},
              ],
            },
          ],
        },
      },
    })}
exit
fi''';

final beginning = [
  answering(0, const {}),
  answering(1, const {}),
  answering(2, const {'sessionId': 'session-1'}),
  answering(3, const {}),
];

String update(Map<String, Object?> update) => saying({
  'method': 'session/update',
  'params': {'sessionId': 'session-1', 'update': update},
});

String word(String text) => update({
  'sessionUpdate': 'agent_message_chunk',
  'content': {'type': 'text', 'text': text},
});

String asksToUse(String id, Map<String, Object?> tool) => saying({
  'id': id,
  'method': 'session/request_permission',
  'params': {
    'toolCall': {'rawInput': tool},
    'options': [
      {'optionId': 'yes', 'kind': 'allow_once'},
      {'optionId': 'always', 'kind': 'allow_always'},
      {'optionId': 'no', 'kind': 'reject_once'},
    ],
  },
});

void main() {
  late String folder;
  late ScriptedProgram gemini;

  setUp(() async {
    folder = await createTemporaryFolder('gemini-');
    gemini = ScriptedProgram(folder);
  });

  tearDown(() => Directory(folder).delete(recursive: true));

  Future<Conversation> start(List<String> script, {double? remaining = 1}) =>
      gemini.start(Assistant.gemini, [usage(remaining), ...beginning, ...script]);

  test('begins a talk with the tools of Obelus and the chosen model', () async {
    await told(await start(const []));
    final [_, signedIn, session, model] = await gemini.heard();
    expect(signedIn['params'], {'methodId': 'oauth-personal'});
    expect((session['params']! as Json)['mcpServers'], [
      {
        'type': 'http',
        'name': 'obelus',
        'url': 'http://127.0.0.1:1/tool',
        'headers': [
          {'name': 'x-obelus', 'value': 'key'},
        ],
      },
    ]);
    expect(
      jsonEncode((session['params']! as Json)['_meta']),
      allOf(contains('Talk.'), contains(r'{\"name\":\"show\"}')),
      reason: 'it need not look the tools up',
    );
    expect(model['method'], 'session/set_model');
    expect(model['params'], {'sessionId': 'session-1', 'modelId': 'quick'});
  });

  test('tells the words as they come, and leaves out everything else', () async {
    final conversation = await start([
      hearing,
      update({'sessionUpdate': 'agent_thought_chunk', 'content': 'secret'}),
      word('Kapanış '),
      word('burada.'),
      update({'sessionUpdate': 'tool_call'}),
      word('Bakalım.'),
      saying({
        'id': 4,
        'result': {'stopReason': 'end_turn'},
      }),
    ]);
    conversation.ask('nerede?');
    expect(await told(conversation), [
      'said Kapanış ',
      'said burada.',
      'paragraph',
      'said Bakalım.',
      'paragraph',
      'turn well',
      'left ',
    ]);
  });

  test('may use the tools of Obelus and nothing else that asks', () async {
    final conversation = await start([
      asksToUse('own', {'ServerName': 'obelus', 'ToolName': 'show'}),
      hearing,
      asksToUse('other', {'CommandLine': 'rm -rf .'}),
      hearing,
    ]);
    await told(conversation);
    final answers = (await gemini.heard()).skip(4).map((answer) => answer['result']);
    expect(answers, [
      {
        'outcome': {'outcome': 'selected', 'optionId': 'yes'},
      },
      {
        'outcome': {'outcome': 'selected', 'optionId': 'no'},
      },
    ]);
  });

  test('stops the answer it is giving, and tells why a turn failed', () async {
    final conversation = await start([
      hearing,
      hearing,
      saying({
        'id': 4,
        'result': {'stopReason': 'cancelled'},
      }),
      hearing,
      saying({
        'id': 5,
        'error': {'code': 1, 'message': 'Authentication required'},
      }),
    ]);
    conversation
      ..ask('nerede?')
      ..interrupt()
      ..ask('kim?');
    expect(await told(conversation), [
      'paragraph',
      'turn well',
      'paragraph',
      'turn Authentication required',
      'left ',
    ]);
    expect((await gemini.heard())[5]['method'], 'session/cancel');
  });

  test('stops at a full limit of the Gemini models', () async {
    Future<LimitReached?> limit(double? remaining) async {
      final conversation = await start(const [], remaining: remaining);
      final reading = conversation.readLimit();
      await told(conversation);
      return reading;
    }

    expect(await limit(0.2), isNull);
    final blind = await gemini.start(Assistant.gemini, beginning);
    await expectLater(blind.readLimit(), throwsA(isA<Exception>()));
    for (final usedUp in [0.0, null]) {
      expect((await limit(usedUp))!.resetsAt, DateTime.utc(2026, 12, 29, 19, 44, 47));
    }
  });

  test('knows whether a plan or a key would pay, and which models there are', () async {
    Future<Login> login(String script) async =>
        Assistant.gemini.program.readLogin(await gemini.write([script]));
    final plan = await login('echo "Signed in as ada (Google OAuth)."');
    expect((plan as PlanLogin).plan, 'Google');
    expect(await login('echo "Signed in with a Gemini API key."'), isA<PaidLogin>());
    expect(await login('echo "Error: not signed in" >&2; exit 1'), isA<NoLogin>());

    final models = await Assistant.gemini.program.readModels(
      await gemini.write([
        r"printf 'gemini-4-neon-high\tGemini Neon (High)\ngemini-4-neon-low\tGemini Neon (Low)\n'",
        r"printf 'gemini-4-hydrogen-low\tGemini Hydrogen (Low)\nclaude-low\tClaude (Low)\n'",
      ]),
    );
    expect(models, [
      (id: 'gemini-4-hydrogen-low', name: 'Gemini Hydrogen'),
      (id: 'gemini-4-neon-low', name: 'Gemini Neon'),
    ]);
  });
}
