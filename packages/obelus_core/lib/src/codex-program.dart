import 'dart:async';

import 'package:collection/collection.dart';

import 'assistant-program.dart';
import 'conversation.dart';
import 'json-file.dart';
import 'login.dart';
import 'rpc-process.dart';

const _limitWait = Duration(seconds: 10);
const _leftOut = ['apps', 'plugins', 'hooks', 'memories', 'multi_agent'];

Future<RpcProcess> _open(CodexProgram codex, String program, {String? folder}) async {
  final rpc = RpcProcess(
    await startProgram(codex, program, [
      'app-server',
      for (final feature in _leftOut) ...['--disable', feature],
    ], folder: folder),
  );
  try {
    await rpc.request('initialize', {
      'clientInfo': {'name': 'obelus', 'title': 'Obelus', 'version': '1'},
    });
    rpc.notify('initialized');
    return rpc;
  } on RpcFailure {
    rpc.close();
    rethrow;
  }
}

final class CodexProgram implements AssistantProgram {
  const CodexProgram();

  @override
  String get command => 'codex';

  @override
  String? get placeInNpm => null;

  @override
  RegExp get paidOrInherited => RegExp('^(OPENAI_|CODEX_(?!HOME))');

  @override
  List<String> get signIn => const ['login'];

  @override
  Future<Login> readLogin(String program) => _ask(program, 'account/read', _loginIn);

  @override
  Future<List<AssistantModel>> readModels(String program) => _ask(program, 'model/list', _modelsIn);

  Future<Answer> _ask<Answer>(
    String program,
    String method,
    Answer Function(Json answer) read,
  ) async {
    final rpc = await _open(this, program);
    rpc.calls.drain<void>().ignore();
    try {
      return read(await rpc.request(method));
    } finally {
      rpc.close();
    }
  }

  static Login _loginIn(Json answer) => switch (answer['account']) {
    // The plans that end so have no limit to stop at, every word is billed.
    {'type': 'chatgpt', 'planType': final String plan} when plan.endsWith('usage_based') =>
      const PaidLogin(),
    {'type': 'chatgpt', 'planType': final String plan} => PlanLogin(
      'ChatGPT ${capitalize(plan.replaceAll('_', ' '))}',
    ),
    null => const NoLogin(),
    _ => const PaidLogin(),
  };

  static List<AssistantModel> _modelsIn(Json answer) {
    final models = (answer['data']! as List<Object?>)
        .cast<Json>()
        .where((model) => model['hidden'] != true)
        .sortedBy<num>((model) => model['isDefault'] == true ? 0 : 1);
    return [
      for (final model in models)
        (id: model['id']! as String, name: (model['displayName']! as String).replaceAll('-', ' ')),
    ];
  }

  @override
  Future<Conversation> start(ConversationSetup setup) async {
    final rpc = await _open(this, setup.program, folder: setup.folder);
    try {
      final config = await rpc.request('config/read');
      final answer = await rpc.request('thread/start', {
        'cwd': setup.folder,
        'model': setup.model,
        'modelProvider': 'openai',
        'baseInstructions': setup.instructions,
        'approvalPolicy': 'never',
        'sandbox': 'read-only',
        'ephemeral': true,
        'config': {
          'project_doc_max_bytes': 0,
          'web_search': 'disabled',
          'mcp_servers': {
            for (final name in _serversIn(config)) name: {'enabled': false},
            if (setup.toolAccess case (:final address, :final headers, definitions: _)?)
              'obelus': {
                'enabled': true,
                'url': address,
                'http_headers': headers,
                'default_tools_approval_mode': 'approve',
              },
          },
        },
      });
      final thread = (answer['thread']! as Json)['id']! as String;
      return CodexConversation._(rpc, thread, setup.model);
    } on RpcFailure {
      rpc.close();
      rethrow;
    }
  }

  static Iterable<String> _serversIn(Json answer) => switch (answer['config']) {
    {'mcp_servers': final Json servers} => servers.keys,
    _ => const [],
  };
}

final class CodexConversation implements Conversation {
  CodexConversation._(this._rpc, this._thread, this._model) {
    _rpc.calls.listen(
      _take,
      onError: (Object problem) => _events.add(ProgramLeft('$problem')),
      onDone: _events.close,
    );
  }

  final RpcProcess _rpc;
  final String _thread;
  final _events = StreamController<ConversationEvent>();
  String _model;
  Future<String?> _turn = Future.value();

  @override
  Stream<ConversationEvent> get events => _events.stream;

  // Codex goes on with credits beyond the plan, so it is not asked while its limit is unknown.
  @override
  Future<LimitReached?> readLimit() async {
    final answer = await _rpc.request('account/rateLimits/read').timeout(_limitWait);
    final limit = _limitIn(answer['rateLimits']);
    return answer['ordinaryUsageAllowed'] == false ? limit ?? const LimitReached(null) : limit;
  }

  @override
  void ask(String text) => _turn = _begin(text);

  Future<String?> _begin(String text) async {
    try {
      final answer = await _rpc.request('turn/start', {
        'threadId': _thread,
        'model': _model,
        'effort': 'low',
        'input': [
          {'type': 'text', 'text': text},
        ],
      });
      return (answer['turn']! as Json)['id']! as String;
    } on RpcFailure catch (failure) {
      if (!_events.isClosed) _events.add(TurnEnded(problem: failure.message));
      return null;
    }
  }

  @override
  void interrupt() => unawaited(
    _turn.then((turn) {
      if (turn == null) return;
      _rpc.request('turn/interrupt', {'threadId': _thread, 'turnId': turn}).ignore();
    }),
  );

  @override
  void useModel(String model) => _model = model;

  @override
  void close() => _rpc.close();

  void _take(RpcCall call) {
    final (:id, :method, :parameters) = call;
    if (id != null) return _rpc.refuse(id);
    final event = switch (method) {
      'item/agentMessage/delta' => Said(parameters['delta']! as String),
      'item/completed' when _isMessage(parameters['item']) => const ParagraphEnded(),
      'turn/completed' => _endOf(parameters['turn']! as Json),
      'account/rateLimits/updated' => _limitIn(parameters['rateLimits']),
      _ => null,
    };
    if (event != null) _events.add(event);
  }

  static bool _isMessage(Object? item) => item is Json && item['type'] == 'agentMessage';

  static ConversationEvent _endOf(Json turn) => switch (turn['error']) {
    {'codexErrorInfo': 'usageLimitExceeded'} => const LimitReached(null),
    {'message': final String problem} when turn['status'] == 'failed' => TurnEnded(
      problem: problem,
    ),
    _ => const TurnEnded(),
  };

  // Beyond a full limit Codex goes on by itself with credits that were bought before.
  static LimitReached? _limitIn(Object? snapshot) {
    if (snapshot is! Json) return null;
    final full = [
      snapshot['primary'],
      snapshot['secondary'],
    ].whereType<Json>().where((window) => (window['usedPercent']! as num) >= 100);
    if (full.isEmpty) return null;
    final at = full.map((window) => window['resetsAt']).whereType<num>().maxOrNull;
    return LimitReached(
      at == null ? null : DateTime.fromMillisecondsSinceEpoch((at * 1000).round()),
    );
  }
}
