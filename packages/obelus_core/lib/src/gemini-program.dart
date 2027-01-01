import 'dart:async';
import 'dart:convert';

import 'package:collection/collection.dart';

import 'assistant-program.dart';
import 'conversation.dart';
import 'json-file.dart';
import 'login.dart';
import 'rpc-process.dart';

const _limitWait = Duration(seconds: 15);
const _protocol = 1;
const _planSignIn = '(Google OAuth)';
const _quickModel = 'gemini-4-hydrogen-low';
const _lowEffort = '-low';
final _effortInName = RegExp(r' \(\w+\)$');

// Google lets other programs use a plan only through Antigravity itself, unchanged and over the
// Agent Client Protocol: antigravity.google/terms
final class GeminiProgram implements AssistantProgram {
  const GeminiProgram();

  @override
  String get command => 'agy';

  @override
  String? get placeInNpm => null;

  @override
  RegExp get paidOrInherited => RegExp('^(GEMINI_|GOOGLE_|ANTIGRAVITY_)');

  @override
  List<String> get signIn => const ['login'];

  @override
  Future<Login> readLogin(String program) async {
    final answer = await runProgram(this, program, const ['login', '--status']);
    if (answer.exitCode != 0) return const NoLogin();
    return '${answer.stdout}${answer.stderr}'.contains(_planSignIn)
        ? const PlanLogin('Google')
        : const PaidLogin();
  }

  @override
  Future<List<AssistantModel>> readModels(String program) async {
    final answer = await runProgram(this, program, const ['models']);
    return [
      for (final line in LineSplitter.split(answer.stdout as String))
        if (line.split('\t') case [final id, final name]
            when name.startsWith('Gemini') && id.endsWith(_lowEffort))
          (id: id, name: name.replaceFirst(_effortInName, '')),
    ].sortedBy<num>((model) => model.id == _quickModel ? 0 : 1);
  }

  @override
  Future<Conversation> start(ConversationSetup setup) async {
    final limit = _readLimit(setup.program)..ignore();
    final rpc = RpcProcess(
      await startProgram(this, setup.program, const [
        'acp',
        '--include-default-customizations=false',
      ], folder: setup.folder),
    );
    try {
      await rpc.request('initialize', {
        'protocolVersion': _protocol,
        'clientInfo': {'name': 'obelus', 'title': 'Obelus', 'version': '1'},
        'clientCapabilities': const <String, Object?>{},
      });
      await rpc.request('authenticate', {'methodId': 'oauth-personal'});
      final answer = await rpc.request('session/new', {
        'cwd': setup.folder,
        'mcpServers': [
          if (setup.toolAccess case (:final address, :final headers, definitions: _)?)
            {
              'type': 'http',
              'name': 'obelus',
              'url': address,
              'headers': [
                for (final MapEntry(key: name, :value) in headers.entries)
                  {'name': name, 'value': value},
              ],
            },
        ],
        '_meta': {
          'antigravity': {
            'systemPrompt': {'append': _instructionsOf(setup)},
          },
        },
      });
      return GeminiConversation._(
        rpc,
        answer['sessionId']! as String,
        limit,
        () => _readLimit(setup.program),
      )..useModel(setup.model);
    } on RpcFailure {
      rpc.close();
      rethrow;
    }
  }

  Future<LimitReached?> _readLimit(String program) async {
    final answer = await runProgram(this, program, const ['usage', '--json']).timeout(_limitWait);
    return _limitIn(jsonDecode(answer.stdout as String));
  }

  static LimitReached? _limitIn(Object? usage) {
    if (usage case {'command': {'data': {'groups': final List<Object?> groups}}}) {
      final full = groups
          .whereType<Json>()
          .expand((group) => (group['buckets']! as List<Object?>).cast<Json>())
          .where((bucket) => '${bucket['id']}'.startsWith('gemini'))
          .where((bucket) => (bucket['remaining_fraction'] as num? ?? 0) <= 0);
      if (full.isEmpty) return null;
      return LimitReached(
        full
            .map((bucket) => bucket['reset_time'])
            .whereType<String>()
            .map(DateTime.parse)
            .maxOrNull,
      );
    }
    throw const FormatException('Antigravity did not tell what is left of the plan');
  }
}

// Antigravity shows its model only the names of the tools and lets it read each definition from a
// file before the first use, which the person would wait for in silence.
String _instructionsOf(ConversationSetup setup) => [
  setup.instructions,
  if (setup.toolAccess case (address: _, headers: _, :final definitions)?) ...[
    '# The tools of the MCP server obelus',
    'These are their whole definitions, so call them at once and never read a definition first.',
    for (final definition in definitions) jsonEncode(definition),
  ],
].join('\n\n');

final class GeminiConversation implements Conversation {
  GeminiConversation._(this._rpc, this._session, this._limit, this._readLimitAgain) {
    _rpc.calls.listen(
      _take,
      onError: (Object problem) => _events.add(ProgramLeft('$problem')),
      onDone: _events.close,
    );
  }

  final RpcProcess _rpc;
  final String _session;
  final Future<LimitReached?> Function() _readLimitAgain;
  final _events = StreamController<ConversationEvent>();
  Future<LimitReached?> _limit;

  @override
  Stream<ConversationEvent> get events => _events.stream;

  // Reading the limits takes seconds, so they are read while the person listens.
  @override
  Future<LimitReached?> readLimit() => _limit;

  @override
  void ask(String text) => unawaited(_ask(text));

  Future<void> _ask(String text) async {
    ConversationEvent end;
    try {
      final answer = await _rpc.request('session/prompt', {
        'sessionId': _session,
        'prompt': [
          {'type': 'text', 'text': text},
        ],
      });
      end = switch (answer['stopReason']) {
        'end_turn' || 'cancelled' => const TurnEnded(),
        final reason => TurnEnded(problem: '$reason'),
      };
    } on RpcFailure catch (failure) {
      end = TurnEnded(problem: failure.message);
    }
    if (_events.isClosed) return;
    _limit = _readLimitAgain()..ignore();
    _events
      ..add(const ParagraphEnded())
      ..add(end);
  }

  @override
  void interrupt() => _rpc.notify('session/cancel', {'sessionId': _session});

  @override
  void useModel(String model) =>
      _rpc.request('session/set_model', {'sessionId': _session, 'modelId': model}).ignore();

  @override
  void close() => _rpc.close();

  void _take(RpcCall call) {
    final (:id, :method, :parameters) = call;
    if (id != null) {
      return method == 'session/request_permission'
          ? _rpc.answer(id, {'outcome': _decide(parameters)})
          : _rpc.refuse(id);
    }
    final event = switch (parameters['update']) {
      {
        'sessionUpdate': 'agent_message_chunk',
        'content': {'type': 'text', 'text': final String text},
      } =>
        Said(text),
      {'sessionUpdate': 'tool_call'} => const ParagraphEnded(),
      _ => null,
    };
    if (event != null) _events.add(event);
  }

  static Json _decide(Json request) {
    final isOwn = switch (request['toolCall']) {
      {'rawInput': {'ServerName': 'obelus'}} => true,
      _ => false,
    };
    final option = (request['options']! as List<Object?>).cast<Json>().firstWhereOrNull(
      (option) => option['kind'] == (isOwn ? 'allow_once' : 'reject_once'),
    );
    return option == null
        ? const {'outcome': 'cancelled'}
        : {'outcome': 'selected', 'optionId': option['optionId']};
  }
}
