import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:obelus_core/obelus_core.dart' show Json;

import 'file-icon-theme.dart';
import 'look.dart';
import 'theme-catalog.dart';
import 'vscode-look.dart';

final class Looks {
  const Looks._(this._looks, [this.fileIcons = const {}]);

  static final own = Looks._({obelusDark.id: Look.night, obelusLight.id: Look.day});

  final Map<String, Look> _looks;
  final Map<IconThemeChoice, FileIconTheme> fileIcons;

  static Future<Looks> load(AssetBundle bundle) async {
    Future<MapEntry<String, Look>> read(ThemeEntry theme, {required bool isDark}) async {
      final ThemeEntry(:id, :gold) = theme;
      final json = jsonDecode(await bundle.loadString('assets/theme/$id.json')) as Json;
      return MapEntry(id, lookOf(json, isDark: isDark, gold: gold));
    }

    return Looks._(
      {
        ...own._looks,
        ...Map.fromEntries(
          await Future.wait([
            for (final theme in darkThemes.where((theme) => theme != obelusDark))
              read(theme, isDark: true),
            for (final theme in lightThemes.where((theme) => theme != obelusLight))
              read(theme, isDark: false),
          ]),
        ),
      },
      {
        for (final choice in IconThemeChoice.values)
          if (choice != IconThemeChoice.none) choice: await FileIconTheme.load(bundle, choice),
      },
    );
  }

  Look operator [](String id) => _looks[id] ?? _looks[obelusDark.id]!;
}
