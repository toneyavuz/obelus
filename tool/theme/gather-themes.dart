import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

const _vscode = 'https://raw.githubusercontent.com/microsoft/vscode/1.151.1/extensions';
const _community = 'https://cdn.jsdelivr.net/npm/tm-themes@1.12.13/themes';
const _target = 'assets/theme';

const _darkSources = {
  'dark-2026': '$_vscode/theme-defaults/themes/2026-dark.json',
  'dark-modern': '$_vscode/theme-defaults/themes/dark_modern.json',
  'dark-plus': '$_vscode/theme-defaults/themes/dark_plus.json',
  'visual-studio-dark': '$_vscode/theme-defaults/themes/dark_vs.json',
  'high-contrast-dark': '$_vscode/theme-defaults/themes/hc_black.json',
  'abyss': '$_vscode/theme-abyss/themes/abyss-color-theme.json',
  'kimbie-dark': '$_vscode/theme-kimbie-dark/themes/kimbie-dark-color-theme.json',
  'monokai': '$_vscode/theme-monokai/themes/monokai-color-theme.json',
  'monokai-dimmed': '$_vscode/theme-monokai-dimmed/themes/dimmed-monokai-color-theme.json',
  'red': '$_vscode/theme-red/themes/Red-color-theme.json',
  'solarized-dark': '$_vscode/theme-solarized-dark/themes/solarized-dark-color-theme.json',
  'tomorrow-night-blue':
      '$_vscode/theme-tomorrow-night-blue/themes/tomorrow-night-blue-color-theme.json',
  'github-dark': '$_community/github-dark-default.json',
  'github-dark-dimmed': '$_community/github-dark-dimmed.json',
  'one-dark-pro': '$_community/one-dark-pro.json',
  'dracula': '$_community/dracula.json',
  'ayu-dark': '$_community/ayu-dark.json',
  'ayu-mirage': '$_community/ayu-mirage.json',
  'night-owl': '$_community/night-owl.json',
  'tokyo-night': '$_community/tokyo-night.json',
  'synthwave-84': '$_community/synthwave-84.json',
  'andromeda': '$_community/andromeeda.json',
  'catppuccin-mocha': '$_community/catppuccin-mocha.json',
  'nord': '$_community/nord.json',
  'gruvbox-dark': '$_community/gruvbox-dark-medium.json',
};

const _lightSources = {
  'light-2026': '$_vscode/theme-defaults/themes/2026-light.json',
  'light-modern': '$_vscode/theme-defaults/themes/light_modern.json',
  'light-plus': '$_vscode/theme-defaults/themes/light_plus.json',
  'visual-studio-light': '$_vscode/theme-defaults/themes/light_vs.json',
  'high-contrast-light': '$_vscode/theme-defaults/themes/hc_light.json',
  'quiet-light': '$_vscode/theme-quietlight/themes/quietlight-color-theme.json',
  'solarized-light': '$_vscode/theme-solarized-light/themes/solarized-light-color-theme.json',
  'github-light': '$_community/github-light-default.json',
  'one-light': '$_community/one-light.json',
  'ayu-light': '$_community/ayu-light.json',
  'night-owl-light': '$_community/night-owl-light.json',
  'catppuccin-latte': '$_community/catppuccin-latte.json',
  'gruvbox-light': '$_community/gruvbox-light-medium.json',
};

// What VS Code itself paints where a theme says nothing.
const _darkDefaults = {
  'editor.background': '#1E1E1E',
  'editor.foreground': '#BBBBBB',
  'input.background': '#3C3C3C',
  'sideBar.background': '#252526',
  'editorLineNumber.foreground': '#858585',
  'editor.selectionBackground': '#264F78',
  'list.hoverBackground': '#2A2D2E',
  'panel.border': '#80808059',
  'terminal.ansiRed': '#CD3131',
  'terminal.ansiGreen': '#0DBC79',
  'terminal.ansiYellow': '#CCA700',
  'terminal.ansiBlue': '#3B8EEA',
  'terminal.ansiMagenta': '#BC3FBC',
  'terminal.ansiCyan': '#11A8CD',
};

const _lightDefaults = {
  'editor.background': '#FFFFFF',
  'editor.foreground': '#333333',
  'input.background': '#FFFFFF',
  'sideBar.background': '#F3F3F3',
  'editorLineNumber.foreground': '#237893',
  'editor.selectionBackground': '#ADD6FF',
  'list.hoverBackground': '#F0F0F0',
  'panel.border': '#80808059',
  'terminal.ansiRed': '#CD3131',
  'terminal.ansiGreen': '#107C10',
  'terminal.ansiYellow': '#BF8803',
  'terminal.ansiBlue': '#0451A5',
  'terminal.ansiMagenta': '#BC05BC',
  'terminal.ansiCyan': '#0598BC',
};

const _contrastDefaults = {
  'high-contrast-dark': {
    'editor.background': '#000000',
    'editor.foreground': '#FFFFFF',
    'input.background': '#000000',
    'sideBar.background': '#000000',
    'editorLineNumber.foreground': '#FFFFFF',
    'contrastBorder': '#6FC3DF',
  },
  'high-contrast-light': {
    'editor.foreground': '#292929',
    'sideBar.background': '#FFFFFF',
    'editorLineNumber.foreground': '#292929',
    'contrastBorder': '#0F4A85',
  },
};

final _comment = RegExp(r'"(?:[^"\\]|\\.)*"|//[^\n]*|/\*[\s\S]*?\*/');
final _lastComma = RegExp(r'"(?:[^"\\]|\\.)*"|,(?=\s*[}\]])');

typedef _Json = Map<String, Object?>;

Future<void> main() async {
  final client = HttpClient();
  await Directory(_target).create(recursive: true);
  for (final (sources, defaults) in [
    (_darkSources, _darkDefaults),
    (_lightSources, _lightDefaults),
  ]) {
    for (final MapEntry(key: id, value: address) in sources.entries) {
      final (:colors, :tokenColors) = await _read(client, Uri.parse(address));
      final theme = {
        'colors': {...defaults, ...?_contrastDefaults[id], ...colors},
        'tokenColors': tokenColors.map(_ruleOf).nonNulls.toList(),
      };
      await File(p.join(_target, '$id.json')).writeAsString('${jsonEncode(theme)}\n');
    }
  }
  client.close();
}

Future<({_Json colors, List<Object?> tokenColors})> _read(HttpClient client, Uri address) async {
  final request = await client.getUrl(address);
  final response = await request.close();
  if (response.statusCode != HttpStatus.ok) {
    throw HttpException('${response.statusCode}', uri: address);
  }
  final theme = jsonDecode(_plain(await utf8.decodeStream(response))) as _Json;
  final included = switch (theme['include']) {
    final String path => await _read(client, address.resolve(path)),
    _ => null,
  };
  return (
    colors: {...?included?.colors, ...?theme['colors'] as _Json?},
    tokenColors: [...?included?.tokenColors, ...?theme['tokenColors'] as List<Object?>?],
  );
}

String _plain(String text) => [_comment, _lastComma].fold(
  text.replaceFirst('\uFEFF', ''),
  (text, dropped) =>
      text.replaceAllMapped(dropped, (match) => match[0]!.startsWith('"') ? match[0]! : ''),
);

_Json? _ruleOf(Object? rule) => switch (rule) {
  {'scope': final Object scope, 'settings': final _Json settings} => {
    'scope': [
      for (final name in scope is List<Object?> ? scope.cast<String>() : [scope as String])
        for (final part in name.split(',')) part.trim(),
    ],
    'settings': settings,
  },
  _ => null,
};
