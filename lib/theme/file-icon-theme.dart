import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:obelus_core/obelus_core.dart' show Json;

import 'look-scope.dart';

enum IconThemeChoice {
  material('Material Icon Theme'),
  seti('Seti (Visual Studio Code)'),
  none('');

  const IconThemeChoice(this.label);

  final String label;
}

sealed class FilePicture {
  const FilePicture();
}

final class DrawnPicture extends FilePicture {
  const DrawnPicture(this.svg);

  final String svg;
}

final class LetterPicture extends FilePicture {
  const LetterPicture(this.code, this.color);

  final int code;
  final Color color;
}

typedef _Names = ({String? file, String? folder, Json names, Json endings, Json folders});

final class FileIconTheme {
  FileIconTheme._(Json theme)
    : _dark = _namesIn(theme),
      _light = _namesIn(theme['light']! as Json),
      _icons = theme['icons']! as Json;

  static Future<FileIconTheme> load(AssetBundle bundle, IconThemeChoice choice) async =>
      FileIconTheme._(
        jsonDecode(await bundle.loadString('assets/icon/${choice.name}.json')) as Json,
      );

  static FileIconTheme? of(BuildContext context) => LookScope.of(context).fileIcons;

  final _Names _dark;
  final _Names _light;
  final Json _icons;

  String? nameOf(String path, {required bool isDark, bool isFolder = false}) {
    final name = path.substring(path.lastIndexOf('/') + 1).toLowerCase();
    final find = isFolder ? _folderIn : _fileIn;
    return (isDark ? null : find(name, _light)) ??
        find(name, _dark) ??
        (isFolder ? _dark.folder : _dark.file);
  }

  FilePicture? operator [](String name) => switch (_icons[name]) {
    final String svg => DrawnPicture(svg),
    {'code': final int code, 'color': final String color} => LetterPicture(
      code,
      Color(0xFF000000 | int.parse(color.substring(1), radix: 16)),
    ),
    _ => null,
  };

  static String? _folderIn(String name, _Names names) => names.folders[name] as String?;

  static String? _fileIn(String name, _Names names) {
    if (names.names[name] case final String icon) return icon;
    for (var dot = name.indexOf('.'); dot != -1; dot = name.indexOf('.', dot + 1)) {
      if (names.endings[name.substring(dot + 1)] case final String icon) return icon;
    }
    return null;
  }

  static _Names _namesIn(Json theme) => (
    file: theme['file'] as String?,
    folder: theme['folder'] as String?,
    names: theme['names']! as Json,
    endings: theme['endings']! as Json,
    folders: theme['folders']! as Json,
  );
}
