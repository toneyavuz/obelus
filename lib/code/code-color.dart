import 'package:re_highlight/languages/all.dart';
import 'package:re_highlight/re_highlight.dart';

import '../theme/code-scope.dart';

typedef CodeToken = ({int start, int end, CodeScope scope});

const _languagesByExtension = {
  'arb': 'json',
  'bash': 'bash',
  'c': 'c',
  'cc': 'cpp',
  'cjs': 'javascript',
  'cmake': 'cmake',
  'cpp': 'cpp',
  'cs': 'csharp',
  'css': 'css',
  'cts': 'typescript',
  'dart': 'dart',
  'diff': 'diff',
  'dockerfile': 'dockerfile',
  'entitlements': 'xml',
  'erl': 'erlang',
  'ex': 'elixir',
  'exs': 'elixir',
  'go': 'go',
  'gql': 'graphql',
  'gradle': 'gradle',
  'graphql': 'graphql',
  'groovy': 'groovy',
  'h': 'cpp',
  'hpp': 'cpp',
  'hs': 'haskell',
  'htm': 'xml',
  'html': 'xml',
  'ini': 'ini',
  'java': 'java',
  'js': 'javascript',
  'json': 'json',
  'jsonc': 'json',
  'jsx': 'javascript',
  'kt': 'kotlin',
  'kts': 'kotlin',
  'less': 'less',
  'lua': 'lua',
  'm': 'objectivec',
  'makefile': 'makefile',
  'md': 'markdown',
  'mjs': 'javascript',
  'mm': 'objectivec',
  'mts': 'typescript',
  'nix': 'nix',
  'patch': 'diff',
  'php': 'php',
  'pl': 'perl',
  'plist': 'xml',
  'properties': 'properties',
  'proto': 'protobuf',
  'ps1': 'powershell',
  'py': 'python',
  'pyi': 'python',
  'r': 'r',
  'rb': 'ruby',
  'rs': 'rust',
  'scala': 'scala',
  'scss': 'scss',
  'sh': 'bash',
  'sql': 'sql',
  'svelte': 'xml',
  'svg': 'xml',
  'swift': 'swift',
  'toml': 'ini',
  'ts': 'typescript',
  'tsx': 'typescript',
  'vue': 'xml',
  'xml': 'xml',
  'yaml': 'yaml',
  'yml': 'yaml',
  'zsh': 'bash',
};

const _namedLanguages = {
  'c',
  'cpp',
  'csharp',
  'dart',
  'go',
  'groovy',
  'java',
  'javascript',
  'kotlin',
  'objectivec',
  'php',
  'python',
  'ruby',
  'rust',
  'scala',
  'swift',
  'typescript',
};

String? languageOf(String path) {
  final name = path.substring(path.lastIndexOf('/') + 1).toLowerCase();
  return _languagesByExtension[name.substring(name.lastIndexOf('.') + 1)];
}

const _controlWords = {
  'as',
  'assert',
  'await',
  'break',
  'case',
  'catch',
  'continue',
  'default',
  'defer',
  'do',
  'done',
  'elif',
  'else',
  'esac',
  'except',
  'export',
  'fi',
  'finally',
  'for',
  'foreach',
  'from',
  'guard',
  'if',
  'import',
  'loop',
  'match',
  'raise',
  'repeat',
  'rethrow',
  'return',
  'switch',
  'then',
  'throw',
  'try',
  'when',
  'while',
  'with',
  'yield',
};

const _selfWords = {'this', 'self', 'super'};

final class _TokenCollector implements HighlightRenderer {
  _TokenCollector({required this.isNamed});

  final bool isNamed;
  final List<CodeToken> tokens = [];
  final List<String?> _open = [];
  int _at = 0;

  @override
  void addText(String text) {
    final scope = _scopeOf(text);
    if (scope != null) tokens.add((start: _at, end: _at + text.length, scope: scope));
    _at += text.length;
  }

  @override
  void openNode(DataNode node) => _open.add(node.scope);

  @override
  void closeNode(DataNode node) => _open.removeLast();

  CodeScope? _scopeOf(String text) {
    for (final name in _open.reversed) {
      if (name == 'subst') return null;
      if (name != null && _named(name, text) != null) return _named(name, text);
    }
    return null;
  }

  CodeScope? _named(String name, String text) => switch (name.split('.').first) {
    'keyword' when _open.contains('literal') => CodeScope.literal,
    'keyword' => _controlWords.contains(text) ? CodeScope.control : CodeScope.keyword,
    'operator' => CodeScope.keyword,
    'built_in' || 'type' => CodeScope.type,
    'title' =>
      name == 'title.function' || _open.contains('function') ? CodeScope.function : CodeScope.type,
    'name' || 'selector-tag' => CodeScope.tag,
    'selector-class' || 'selector-id' || 'selector-pseudo' => CodeScope.attribute,
    'attr' => switch (null) {
      _ when _open.contains('tag') => CodeScope.attribute,
      _ when isNamed => CodeScope.property,
      _ => CodeScope.key,
    },
    'attribute' => CodeScope.key,
    'property' => CodeScope.property,
    'string' || 'char' || 'link' || 'code' || 'addition' => CodeScope.string,
    'regexp' => CodeScope.regexp,
    'number' => CodeScope.number,
    'literal' => CodeScope.literal,
    'variable' => switch (name) {
      'variable.language' => CodeScope.self,
      'variable.constant' => CodeScope.constant,
      _ => CodeScope.variable,
    },
    'template-variable' => CodeScope.variable,
    'meta' || 'symbol' => CodeScope.decorator,
    'comment' || 'quote' || 'doctag' || 'deletion' => CodeScope.comment,
    'section' || 'strong' => CodeScope.heading,
    _ => null,
  };
}

final _highlighter = Highlight()..registerLanguages(builtinAllLanguages);

final _word = RegExp(r'(?:[A-Za-z_]|\$(?!\{))[\w$]*');
final _call = RegExp(r'\s*\(');
final _typeName = RegExp(r'^[A-Z][A-Za-z\d]*[a-z]');
final _constantName = RegExp(r'^[A-Z][A-Z\d_]+$');

CodeScope _scopeOfName(String text, int start, int end) {
  final name = text.substring(start, end);
  return switch (null) {
    _ when _selfWords.contains(name) => CodeScope.self,
    _ when _typeName.hasMatch(name) => CodeScope.type,
    _ when _call.matchAsPrefix(text, end) != null => CodeScope.function,
    _ when _constantName.hasMatch(name) => CodeScope.constant,
    _ when start > 0 && text[start - 1] == '.' => CodeScope.property,
    _ => CodeScope.variable,
  };
}

List<CodeToken> _namesIn(String text, List<CodeToken> known) {
  final found = <CodeToken>[];
  var at = 0;
  void searchUntil(int gapEnd) {
    for (final word in _word.allMatches(text.substring(at, gapEnd))) {
      final (start, end) = (at + word.start, at + word.end);
      found.add((start: start, end: end, scope: _scopeOfName(text, start, end)));
    }
  }

  for (final token in known) {
    searchUntil(token.start);
    at = token.end;
  }
  searchUntil(text.length);
  return found;
}

List<List<CodeToken>> colorize(String text, String? language) {
  final lineCount = '\n'.allMatches(text).length + 1;
  final lines = List.generate(lineCount, (_) => <CodeToken>[]);
  if (language == null) return lines;
  final isNamed = _namedLanguages.contains(language);
  final collector = _TokenCollector(isNamed: isNamed);
  _highlighter.highlight(code: text, language: language).render(collector);
  final tokens = [...collector.tokens, if (isNamed) ..._namesIn(text, collector.tokens)]
    ..sort((left, right) => left.start.compareTo(right.start));

  var line = 0;
  var lineStart = 0;
  var lineEnd = text.indexOf('\n');
  if (lineEnd == -1) lineEnd = text.length;
  for (final (:start, :end, :scope) in tokens) {
    var from = start;
    while (from < end) {
      while (from > lineEnd || (from == lineEnd && lineEnd < text.length)) {
        if (from == lineEnd) from++;
        line++;
        lineStart = lineEnd + 1;
        final next = text.indexOf('\n', lineStart);
        lineEnd = next == -1 ? text.length : next;
        if (from >= end) break;
      }
      if (from >= end) break;
      final to = end < lineEnd ? end : lineEnd;
      if (to > from) {
        lines[line].add((start: from - lineStart, end: to - lineStart, scope: scope));
      }
      from = to;
    }
  }
  return lines;
}
