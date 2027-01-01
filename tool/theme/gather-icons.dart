import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as p;

const _seti =
    'https://raw.githubusercontent.com/microsoft/vscode/1.151.1/extensions/theme-seti/icons';
const _material = 'https://registry.npmjs.org/material-icon-theme/-/material-icon-theme-5.41.0.tgz';
const _target = 'assets/icon';

// VS Code asks the installed languages which ending belongs to which language.
const _endingsOf = {
  'c': ['c', 'h'],
  'cpp': ['cc', 'cpp', 'hpp'],
  'csharp': ['cs'],
  'css': ['css'],
  'dart': ['dart'],
  'diff': ['diff', 'patch'],
  'elixir': ['ex', 'exs'],
  'go': ['go'],
  'graphql': ['graphql', 'gql'],
  'groovy': ['groovy'],
  'haskell': ['hs'],
  'html': ['html', 'htm'],
  'ini': ['ini'],
  'java': ['java'],
  'javascript': ['js', 'mjs', 'cjs'],
  'javascriptreact': ['jsx'],
  'json': ['json', 'arb'],
  'jsonc': ['jsonc'],
  'kotlin': ['kt', 'kts'],
  'less': ['less'],
  'lua': ['lua'],
  'markdown': ['md'],
  'objective-c': ['m'],
  'objective-cpp': ['mm'],
  'perl': ['pl'],
  'php': ['php'],
  'powershell': ['ps1'],
  'properties': ['properties'],
  'python': ['py', 'pyi'],
  'r': ['r'],
  'ruby': ['rb'],
  'rust': ['rs'],
  'scala': ['scala'],
  'scss': ['scss'],
  'shellscript': ['sh', 'bash', 'zsh'],
  'sql': ['sql'],
  'svelte': ['svelte'],
  'swift': ['swift'],
  'toml': ['toml'],
  'typescript': ['ts', 'mts', 'cts'],
  'typescriptreact': ['tsx'],
  'vue': ['vue'],
  'xml': ['xml', 'plist'],
  'yaml': ['yaml', 'yml'],
};

const _namesOf = {'dockerfile': 'dockerfile', 'makefile': 'makefile'};

typedef _Json = Map<String, Object?>;

Future<void> main() async {
  await Directory(_target).create(recursive: true);
  final client = HttpClient();
  final seti = _themeOf(
    jsonDecode(utf8.decode(await _fetch(client, '$_seti/vs-seti-icon-theme.json'))) as _Json,
    (definition) => {
      'code': int.parse((definition['fontCharacter']! as String).substring(1), radix: 16),
      'color': definition['fontColor'],
    },
  );
  await _write('seti.json', seti);
  await File(p.join(_target, 'seti.ttf'))
      .writeAsBytes(_unpackFont(await _fetch(client, '$_seti/seti.woff')));

  final folder = await Directory.systemTemp.createTemp('icons-');
  final archive = File(p.join(folder.path, 'icons.tgz'));
  await archive.writeAsBytes(await _fetch(client, _material));
  await Process.run('tar', ['-xzf', archive.path, '-C', folder.path]);
  final home = p.join(folder.path, 'package', 'dist');
  final material = _themeOf(
    jsonDecode(await File(p.join(home, 'material-icons.json')).readAsString()) as _Json,
    (definition) => File(p.join(home, definition['iconPath']! as String)).readAsStringSync(),
  );
  await _write('material.json', material);
  await folder.delete(recursive: true);
  client.close();
}

Future<Uint8List> _fetch(HttpClient client, String address) async {
  final response = await (await client.getUrl(Uri.parse(address))).close();
  if (response.statusCode != HttpStatus.ok) throw HttpException(address);
  return (await response.fold(BytesBuilder(), (all, part) => all..add(part))).takeBytes();
}

Future<void> _write(String name, _Json theme) =>
    File(p.join(_target, name)).writeAsString('${jsonEncode(theme)}\n');

_Json _themeOf(_Json theme, Object Function(_Json definition) iconOf) {
  _Json part(_Json part) {
    final languages = part['languageIds'] as _Json? ?? const {};
    return {
      'file': ?part['file'],
      'folder': ?part['folder'],
      'names': {
        for (final MapEntry(key: language, value: name) in _namesOf.entries)
          name: ?languages[language],
        ..._lowered(part['fileNames']),
      },
      'endings': {
        for (final MapEntry(key: language, value: endings) in _endingsOf.entries)
          for (final ending in endings) ending: ?languages[language],
        ..._lowered(part['fileExtensions']),
      },
      'folders': _lowered(part['folderNames']),
    };
  }

  final (dark, light) = (part(theme), part(theme['light']! as _Json));
  final used = {
    for (final part in [dark, light]) ...[
      ?part['file'],
      ?part['folder'],
      for (final names in ['names', 'endings', 'folders']) ...(part[names]! as _Json).values,
    ],
  };
  return {
    ...dark,
    'light': light,
    'icons': {
      for (final MapEntry(:key, :value) in (theme['iconDefinitions']! as _Json).entries)
        if (used.contains(key)) key: iconOf(value! as _Json),
    },
  };
}

_Json _lowered(Object? names) => {
  for (final MapEntry(:key, :value) in (names as _Json? ?? const {}).entries)
    key.toLowerCase(): value,
};

// Flutter reads no WOFF, which is a TTF whose tables are packed one by one.
Uint8List _unpackFont(Uint8List packed) {
  final (packedHeader, packedEntry, header, entry) = (44, 20, 12, 16);
  final source = ByteData.sublistView(packed);
  final count = source.getUint16(12);
  final font = BytesBuilder();
  final directory = ByteData(header + count * entry)
    ..setUint32(0, source.getUint32(4))
    ..setUint16(4, count);
  final power = count.bitLength - 1;
  directory
    ..setUint16(6, 16 << power)
    ..setUint16(8, power)
    ..setUint16(10, count * 16 - (16 << power));
  for (var index = 0; index < count; index++) {
    final from = packedHeader + index * packedEntry;
    final to = header + index * entry;
    final [offset, packedLength, length, checksum] = [
      for (var field = 1; field <= 4; field++) source.getUint32(from + field * 4),
    ];
    final table = Uint8List.sublistView(packed, offset, offset + packedLength);
    directory
      ..setUint32(to, source.getUint32(from))
      ..setUint32(to + 4, checksum)
      ..setUint32(to + 8, directory.lengthInBytes + font.length)
      ..setUint32(to + 12, length);
    font
      ..add(packedLength < length ? zlib.decode(table) : table)
      ..add(Uint8List(-length % 4));
  }
  return Uint8List.fromList([...directory.buffer.asUint8List(), ...font.takeBytes()]);
}
