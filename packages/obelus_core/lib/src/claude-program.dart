import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:collection/collection.dart';

import 'assistant-program.dart';
import 'conversation.dart';
import 'json-file.dart';
import 'login.dart';

// Claude Code does not document the request for the limits, so a version that leaves it unanswered
// must not hold up the question.
const _limitWait = Duration(seconds: 3);

final class ClaudeProgram implements AssistantProgram {
  const ClaudeProgram();

  @override
  String get command => 'claude';

  @override
  String get placeInNpm => 'node_modules/@anthropic-ai/claude-code/bin/claude.exe';

  @override
  RegExp get paidOrInherited => RegExp(r'^(ANTHROPIC_|CLAUDE_CODE_|CLAUDECODE$)');

  @override
  List<String> get signIn => const ['auth', 'login'];

  @override
  Future<Login> readLogin(String program) async {
    final answer = await runProgram(this, program, const ['auth', 'status']);
    try {
      return switch (jsonDecode(answer.stdout as String)) {
        {'loggedIn': true, 'authMethod': 'claude.ai', 'subscriptionType': final String plan} =>
          PlanLogin('Claude ${capitalize(plan)}'),
        {'loggedIn': true} => const PaidLogin(),
        _ => const NoLogin(),
      };
    } on FormatException {
      return const NoLogin();
    }
  }

  @override
  Future<List<AssistantModel>> readModels(String program) async => const [
    (id: 'sonnet', name: 'Sonnet'),
    (id: 'opus', name: 'Opus'),
    (id: 'haiku', name: 'Haiku'),
  ];

  @override
  Future<Conversation> start(ConversationSetup setup) async => ClaudeConversation._(
    await startProgram(this, setup.program, argumentsOf(setup), folder: setup.folder),
    setup.model,
  );

  static List<String> argumentsOf(ConversationSetup setup) => [
    '--print',
    ...['--input-format', 'stream-json'],
    ...['--output-format', 'stream-json'],
    '--include-partial-messages',
    '--verbose',
    ...['--model', setup.model],
    ...['--effort', 'low'],
    ...['--system-prompt', setup.instructions],
    if (setup.toolAccess case (:final address, :final headers, definitions: _)) ...[
      ...['--tools', 'Read,Grep,Glob'],
      ...['--allowedTools', 'mcp__obelus__*'],
      '--mcp-config',
      jsonEncode({
        'mcpServers': {
          'obelus': {'type': 'http', 'url': address, 'headers': headers},
        },
      }),
    ] else ...[
      '--tools',
      '',
    ],
    ...['--setting-sources', ''],
    '--strict-mcp-config',
    '--no-session-persistence',
  ];
}

final class ClaudeConversation implements Conversation {
  ClaudeConversation._(this._process, this._model) {
    _process.stdin.done.ignore();
  }

  final Process _process;
  final Map<String, Completer<LimitReached?>> _readings = {};
  String _model;
  int _requests = 0;

  @override
  Stream<ConversationEvent> get events async* {
    final problems = _process.stderr.transform(utf8.decoder).join();
    final lines = _process.stdout.transform(utf8.decoder).transform(const LineSplitter());
    await for (final line in lines) {
      final message = _decode(line);
      if (message case {'type': 'control_response', 'response': final Json answer}) {
        _readings.remove(answer['request_id'])?.complete(_limitInUsage(answer['response']));
      } else if (_eventIn(message) case final event?) {
        yield event;
      }
    }
    yield ProgramLeft((await problems).trim());
  }

  @override
  Future<LimitReached?> readLimit() {
    final reading = Completer<LimitReached?>();
    _readings[_request({'subtype': 'get_usage', 'skip_behaviors': true})] = reading;
    return reading.future.timeout(_limitWait, onTimeout: () => null);
  }

  @override
  void ask(String text) => _send({
    'type': 'user',
    'message': {'role': 'user', 'content': text},
    'parent_tool_use_id': null,
  });

  @override
  void interrupt() => _request({'subtype': 'interrupt'});

  @override
  void useModel(String model) {
    _model = model;
    _request({'subtype': 'set_model', 'model': model});
  }

  @override
  void close() => _process.kill();

  String _request(Json request) {
    final id = 'obelus-${_requests++}';
    _send({'type': 'control_request', 'request_id': id, 'request': request});
    return id;
  }

  void _send(Json message) => _process.stdin.writeln(jsonEncode(message));

  static Object? _decode(String line) {
    try {
      return jsonDecode(line);
    } on FormatException {
      return null;
    }
  }

  static ConversationEvent? _eventIn(Object? message) => switch (message) {
    {
      'type': 'stream_event',
      'event': {
        'type': 'content_block_delta',
        'delta': {'type': 'text_delta', 'text': final String text},
      },
    } =>
      Said(text),
    {'type': 'stream_event', 'event': {'type': 'content_block_stop'}} => const ParagraphEnded(),
    {'type': 'result', 'is_error': true, 'subtype': 'error_during_execution'} => const TurnEnded(),
    {'type': 'result', 'is_error': true, 'result': final String problem} => TurnEnded(
      problem: problem,
    ),
    {'type': 'result', 'is_error': true, 'subtype': final String problem} => TurnEnded(
      problem: problem,
    ),
    {'type': 'result'} => const TurnEnded(),
    {'type': 'rate_limit_event', 'rate_limit_info': final Json info} => _limitIn(info),
    _ => null,
  };

  LimitReached? _limitInUsage(Object? usage) {
    if (usage case {'rate_limits': {'limits': final List<Object?> limits}}) {
      final usedUp = limits.whereType<Json>().where(_isUsedUp).toList();
      if (usedUp.isEmpty) return null;
      return LimitReached(
        [
          for (final limit in usedUp)
            if (limit['resets_at'] case final String at) DateTime.parse(at),
        ].maxOrNull,
      );
    }
    return null;
  }

  bool _isUsedUp(Json limit) {
    final percent = limit['percent'];
    if (percent is! num || percent < 100) return false;
    return switch (limit['scope']) {
      null => true,
      {'model': {'display_name': final String name}} => name.toLowerCase().contains(_model),
      _ => false,
    };
  }

  static LimitReached? _limitIn(Json info) {
    final windows = info['unifiedWindows'];
    final full = [
      if (windows is Json)
        for (final window in windows.values)
          if (window case {'utilization': final num used, 'resetsAt': final num at} when used >= 1)
            at,
      if (info['usageScopes'] case {'claimed': {'at_limit': true, 'resets_at': final num at}}) at,
    ];
    final isReached =
        full.isNotEmpty || info['status'] == 'rejected' || info['isUsingOverage'] == true;
    if (!isReached) return null;
    final at = full.maxOrNull ?? info['resetsAt'];
    return LimitReached(
      at is num ? DateTime.fromMillisecondsSinceEpoch((at * 1000).round()) : null,
    );
  }
}
