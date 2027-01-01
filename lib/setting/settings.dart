import 'package:flutter/foundation.dart';
import 'package:obelus_core/obelus_core.dart';

import '../language/language.dart';
import '../map/map-view-kind.dart';
import '../theme/code-font.dart';
import '../theme/file-icon-theme.dart';
import '../theme/theme-catalog.dart';
import '../voice/voice-choice.dart';

@immutable
final class Settings {
  const Settings({
    this.language = Language.english,
    this.theme = defaultDarkTheme,
    this.darkTheme = defaultDarkTheme,
    this.lightTheme = defaultLightTheme,
    this.iconTheme = IconThemeChoice.material,
    this.font = CodeFont.defaultFamily,
    this.fontSize = defaultFontSize,
    this.lineHeight = defaultLineHeight,
    this.hasLigatures = false,
    this.assistant,
    this.models = const {},
    this.voice = VoiceChoice.woman4,
    this.mapView = MapViewKind.automatic,
  });

  factory Settings.fromJson(Json stored) {
    Value read<Value>(String name, Value otherwise) => switch (stored[name]) {
      final Value value => value,
      _ => otherwise,
    };
    String themeIn(String name, List<ThemeEntry> themes, String otherwise) {
      final id = read(name, otherwise);
      return themes.any((theme) => theme.id == id) ? id : otherwise;
    }

    return Settings(
      language: Language.of(read('language', null)),
      theme: stored['theme'] == systemTheme
          ? systemTheme
          : themeIn('theme', const [...darkThemes, ...lightThemes], defaultDarkTheme),
      darkTheme: themeIn('darkTheme', darkThemes, defaultDarkTheme),
      lightTheme: themeIn('lightTheme', lightThemes, defaultLightTheme),
      iconTheme:
          IconThemeChoice.values.asNameMap()[stored['iconTheme']] ?? IconThemeChoice.material,
      font: read('font', CodeFont.defaultFamily),
      fontSize: _fontSizeOf(read<num>('fontSize', defaultFontSize)),
      lineHeight: _lineHeightOf(read<num>('lineHeight', defaultLineHeight)),
      hasLigatures: read('hasLigatures', false),
      assistant: Assistant.values.asNameMap()[stored['assistant']],
      models: {
        for (final MapEntry(:key, :value) in read<Json>('models', const {}).entries)
          if ((Assistant.values.asNameMap()[key], value) case (
            final assistant?,
            final String model,
          ))
            assistant: model,
      },
      voice: VoiceChoice.values.asNameMap()[stored['voice']] ?? VoiceChoice.woman4,
      mapView: MapViewKind.values.asNameMap()[stored['mapView']] ?? MapViewKind.automatic,
    );
  }

  static const systemTheme = 'system';
  static const defaultDarkTheme = 'dark-2026';
  static const defaultLightTheme = 'light-2026';

  static const defaultFontSize = 15;
  static const smallestFontSize = 11;
  static const largestFontSize = 28;

  static const defaultLineHeight = 1.6;
  static const smallestLineHeight = 1.0;
  static const largestLineHeight = 2.4;

  final Language language;
  final String theme;
  final String darkTheme;
  final String lightTheme;
  final IconThemeChoice iconTheme;
  final String font;
  final int fontSize;
  final double lineHeight;
  final bool hasLigatures;
  final Assistant? assistant;
  final Map<Assistant, String> models;
  final VoiceChoice voice;
  final MapViewKind mapView;

  bool get followsSystem => theme == systemTheme;

  CodeFont get codeFont => CodeFont(
    family: font,
    size: fontSize.toDouble(),
    lineHeight: lineHeight,
    hasLigatures: hasLigatures,
  );

  String themeOn(Brightness brightness) => switch (brightness) {
    _ when !followsSystem => theme,
    Brightness.dark => darkTheme,
    Brightness.light => lightTheme,
  };

  Settings copyWith({
    Language? language,
    String? theme,
    String? darkTheme,
    String? lightTheme,
    IconThemeChoice? iconTheme,
    String? font,
    int? fontSize,
    double? lineHeight,
    bool? hasLigatures,
    Assistant? assistant,
    Map<Assistant, String>? models,
    VoiceChoice? voice,
    MapViewKind? mapView,
  }) => Settings(
    language: language ?? this.language,
    theme: theme ?? this.theme,
    darkTheme: darkTheme ?? this.darkTheme,
    lightTheme: lightTheme ?? this.lightTheme,
    iconTheme: iconTheme ?? this.iconTheme,
    font: font ?? this.font,
    fontSize: _fontSizeOf(fontSize ?? this.fontSize),
    lineHeight: _lineHeightOf(lineHeight ?? this.lineHeight),
    hasLigatures: hasLigatures ?? this.hasLigatures,
    assistant: assistant ?? this.assistant,
    models: models ?? this.models,
    voice: voice ?? this.voice,
    mapView: mapView ?? this.mapView,
  );

  Json toJson() => {
    'language': language.code,
    'theme': theme,
    'darkTheme': darkTheme,
    'lightTheme': lightTheme,
    'iconTheme': iconTheme.name,
    'font': font,
    'fontSize': fontSize,
    'lineHeight': lineHeight,
    'hasLigatures': hasLigatures,
    'assistant': assistant?.name,
    'models': {for (final MapEntry(:key, :value) in models.entries) key.name: value},
    'voice': voice.name,
    'mapView': mapView.name,
  };

  static int _fontSizeOf(num size) => size.round().clamp(smallestFontSize, largestFontSize);

  static double _lineHeightOf(num height) =>
      height.toDouble().clamp(smallestLineHeight, largestLineHeight);
}
