import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

const _channel = MethodChannel('obelus/font');

const _windowsFonts = {
  'Cascadia Code': 'CascadiaCode.ttf',
  'Cascadia Mono': 'CascadiaMono.ttf',
  'Consolas': 'consola.ttf',
  'Courier New': 'cour.ttf',
  'Lucida Console': 'lucon.ttf',
};

final systemFontsProvider = FutureProvider<List<String>>((ref) => _listCodeFonts());

Future<List<String>> _listCodeFonts() async {
  try {
    if (Platform.isMacOS) return await _channel.invokeListMethod<String>('listCodeFonts') ?? [];
    if (Platform.isLinux) {
      final fonts = await Process.run('fc-list', [':spacing=mono', 'family']);
      return readFontList(fonts.stdout as String);
    }
    final folder = p.join(Platform.environment['WINDIR'] ?? r'C:\Windows', 'Fonts');
    return [
      for (final MapEntry(key: font, value: file) in _windowsFonts.entries)
        if (File(p.join(folder, file)).existsSync()) font,
    ];
  } on Exception {
    return const [];
  }
}

List<String> readFontList(String families) => {
  for (final line in const LineSplitter().convert(families))
    if (line.split(',').first.trim() case final family when family.isNotEmpty) family,
}.toList()..sort();
