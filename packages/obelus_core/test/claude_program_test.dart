@TestOn('!windows')
library;

import 'dart:convert';
import 'dart:io';

import 'package:obelus_core/obelus_core.dart';
import 'package:obelus_core/src/claude-program.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

import 'support/project_fixture.dart';
import 'support/scripted_program.dart';

String part(Object event) => saying({'type': 'stream_event', 'event': event});

String word(String text) => part({
  'type': 'content_block_delta',
  'delta': {'type': 'text_delta', 'text': text},
});

final paragraphEnd = part({'type': 'content_block_stop'});

void main() {
  late String folder;

  setUp(() async => folder = await createTemporaryFolder('claude-'));

  tearDown(() => Directory(folder).delete(recursive: true));

  Future<Conversation> start(List<String> script) =>
      ScriptedProgram(folder).start(Assistant.claude, script);

  test('tells the words as they come, and leaves out everything else', () async {
    final claude = await start([
      'read question',
      saying({'type': 'system', 'subtype': 'init'}),
      'echo "not json"',
      word('Kapanış '),
      word('burada.'),
      paragraphEnd,
      saying({'type': 'result', 'subtype': 'success', 'is_error': false, 'result': 'Kapanış.'}),
    ]);
    claude.ask('nerede?');
    expect(await told(claude), [
      'said Kapanış ',
      'said burada.',
      'paragraph',
      'turn well',
      'left ',
    ]);
  });

  test('tells when the plan is used up, before anything beyond it could be charged', () async {
    Map<String, Object?> window(num share) => {'utilization': share, 'resetsAt': 1798311000};
    String limit(Map<String, Object?> info) =>
        saying({'type': 'rate_limit_event', 'rate_limit_info': info});
    final claude = await start([
      limit({
        'status': 'allowed',
        'isUsingOverage': false,
        'unifiedWindows': {'five_hour': window(0.98), 'seven_day': window(0.4)},
      }),
      limit({
        'status': 'allowed_warning',
        'unifiedWindows': {'five_hour': window(1), 'seven_day': window(0.4)},
      }),
      limit({'status': 'rejected', 'resetsAt': 1798311000}),
      limit({'status': 'allowed', 'isUsingOverage': true}),
      limit({
        'status': 'allowed',
        'usageScopes': {
          'claimed': {'at_limit': false, 'resets_at': 1798311000},
          'others': {
            'fable': {'at_limit': true, 'resets_at': 1798311000},
          },
        },
      }),
      limit({
        'status': 'allowed',
        'usageScopes': {
          'claimed': {'at_limit': true, 'resets_at': 1798311000},
        },
      }),
    ]);
    expect(await told(claude), [
      'limited until 2026-12-26T18:50:00.000Z',
      'limited until 2026-12-26T18:50:00.000Z',
      'limited until null',
      'limited until 2026-12-26T18:50:00.000Z',
      'left ',
    ]);
  });

  group('before a question', () {
    Map<String, Object?> limit(num percent, {String? model, String? resetsAt}) => {
      'percent': percent,
      'resets_at': resetsAt,
      'scope': model == null
          ? null
          : {
              'model': {'display_name': model},
            },
    };

    Future<LimitReached?> readLimit(Map<String, Object?> answer, {String? model}) async {
      final claude = await start([
        if (model != null) 'read model',
        'read request',
        'echo "\$request" > "$folder/heard"',
        saying({
          'type': 'control_response',
          'response': {'request_id': model == null ? 'obelus-0' : 'obelus-1', ...answer},
        }),
      ]);
      if (model != null) claude.useModel(model);
      final reading = claude.readLimit();
      await told(claude);
      return reading;
    }

    Map<String, Object?> usage(List<Map<String, Object?>> limits) => {
      'subtype': 'success',
      'response': {
        'rate_limits': {'limits': limits},
      },
    };

    const early = '2026-12-28T01:50:00+00:00';
    const late = '2026-12-31T13:00:00+00:00';

    test('finds room in the plan without asking the model', () async {
      expect(await readLimit(usage([limit(99, resetsAt: early), limit(28)])), isNull);
      final heard = await File(p.join(folder, 'heard')).readAsString();
      expect(
        jsonDecode(heard),
        containsPair('request', {'subtype': 'get_usage', 'skip_behaviors': true}),
      );
    });

    test('finds the plan used up until the last of its full limits renews', () async {
      final full = usage([limit(100, resetsAt: late), limit(100, resetsAt: early)]);
      expect((await readLimit(full))?.resetsAt, DateTime.parse(late));
      expect((await readLimit(usage([limit(100)])))?.resetsAt, isNull);
      expect(await readLimit(usage([limit(100)])), isNotNull);
    });

    test('counts a limit of one model only while that model talks', () async {
      final opus = usage([limit(100, model: 'Opus', resetsAt: late)]);
      expect(await readLimit(opus), isNull);
      expect(await readLimit(opus, model: 'opus'), isNotNull);
    });

    test('goes on when this version of Claude Code cannot tell', () async {
      expect(await readLimit({'subtype': 'error', 'error': 'Unsupported'}), isNull);
      final silent = await start(['exec sleep 30']);
      expect(await silent.readLimit(), isNull);
      silent.close();
    });
  });

  test('hands Claude Code nothing that is paid for by use', () {
    final environment = environmentFor(Assistant.claude.program, '/opt/claude/bin/claude', const {
      'HOME': '/home/ada',
      'PATH': '/bin',
      'ANTHROPIC_API_KEY': 'key',
      'ANTHROPIC_AUTH_TOKEN': 'token',
      'ANTHROPIC_BASE_URL': 'https://gateway',
      'CLAUDE_CODE_USE_BEDROCK': '1',
      'CLAUDECODE': '1',
    });
    expect(environment, {'HOME': '/home/ada', 'PATH': '/opt/claude/bin:/bin'});
  });

  test('knows whether a plan or a key would pay', () async {
    final program = p.join(folder, 'claude');
    Future<Login> login(String answer) async {
      await File(program).writeAsString('#!/bin/sh\n$answer\n');
      await Process.run('chmod', ['+x', program]);
      return Assistant.claude.program.readLogin(program);
    }

    final plan = await login(
      saying({'loggedIn': true, 'authMethod': 'claude.ai', 'subscriptionType': 'team'}),
    );
    expect((plan as PlanLogin).plan, 'Claude Team');
    expect(await login(saying({'loggedIn': true, 'authMethod': 'api_key'})), isA<PaidLogin>());
    expect(await login(saying({'loggedIn': true, 'authMethod': 'console'})), isA<PaidLogin>());
    expect(await login(saying({'loggedIn': false, 'authMethod': 'none'})), isA<NoLogin>());
    expect(await login('echo unknown command; exit 1'), isA<NoLogin>());
  });

  test('sends questions and wishes as Claude Code expects them', () async {
    final claude = await start(['cat > "$folder/heard"']);
    claude
      ..ask('satır\niki')
      ..interrupt()
      ..useModel('opus');
    await until(() async {
      final heard = File(p.join(folder, 'heard'));
      return heard.existsSync() && (await heard.readAsLines()).length == 3;
    });
    final heard = (await File(p.join(folder, 'heard')).readAsLines()).map(jsonDecode).toList();
    expect(heard, [
      {
        'type': 'user',
        'message': {'role': 'user', 'content': 'satır\niki'},
        'parent_tool_use_id': null,
      },
      {
        'type': 'control_request',
        'request_id': 'obelus-0',
        'request': {'subtype': 'interrupt'},
      },
      {
        'type': 'control_request',
        'request_id': 'obelus-1',
        'request': {'subtype': 'set_model', 'model': 'opus'},
      },
    ]);
    claude.close();
  });

  test('tells why a turn failed, but takes an interrupted one as ended', () async {
    final claude = await start([
      saying({'type': 'result', 'is_error': true, 'subtype': 'success', 'result': 'Not logged in'}),
      saying({'type': 'result', 'is_error': true, 'subtype': 'error_during_execution'}),
      saying({'type': 'result', 'is_error': true, 'subtype': 'error_max_turns'}),
      'echo "out of memory" >&2',
    ]);
    expect(await told(claude), [
      'turn Not logged in',
      'turn well',
      'turn error_max_turns',
      'left out of memory',
    ]);
  });

  test('knows where Claude Code is installed, also through npm on Windows', () {
    expect(
      placesOf(Assistant.claude.program, {
        'HOME': '/home/reader',
        'PATH': '/usr/bin',
      }, isWindows: false),
      containsAllInOrder(['/usr/bin/claude', '/home/reader/.local/bin/claude']),
    );
    expect(
      placesOf(Assistant.claude.program, {
        'USERPROFILE': r'C:\Users\reader',
        'Path': r'C:\Windows;D:\node',
        'APPDATA': r'C:\Users\reader\AppData\Roaming',
      }, isWindows: true),
      containsAll([
        r'C:\Users\reader\.local\bin\claude.exe',
        r'D:\node\node_modules\@anthropic-ai\claude-code\bin\claude.exe',
        r'C:\Users\reader\AppData\Roaming\npm\node_modules\@anthropic-ai\claude-code\bin\claude.exe',
      ]),
    );
  });

  test('gives Claude only the tools for reading and the ones of Obelus', () {
    const setup = ConversationSetup(
      program: 'claude',
      folder: '/shop',
      model: 'opus',
      instructions: 'Talk.',
      toolAccess: (
        address: 'http://127.0.0.1:1/tool',
        headers: {'x-obelus': 'key'},
        definitions: [],
      ),
    );
    final arguments = ClaudeProgram.argumentsOf(setup);
    String after(String name) => arguments[arguments.indexOf(name) + 1];
    expect(after('--tools'), 'Read,Grep,Glob');
    expect(after('--allowedTools'), 'mcp__obelus__*');
    expect(after('--setting-sources'), isEmpty);
    expect(arguments, contains('--strict-mcp-config'));
    expect(jsonDecode(after('--mcp-config')), {
      'mcpServers': {
        'obelus': {
          'type': 'http',
          'url': 'http://127.0.0.1:1/tool',
          'headers': {'x-obelus': 'key'},
        },
      },
    });
  });
}
