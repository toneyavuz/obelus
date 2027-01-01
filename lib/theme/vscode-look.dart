import 'dart:ui' show Color, FontStyle, FontWeight, TextDecoration;

import 'package:flutter/painting.dart' show TextStyle;
import 'package:obelus_core/obelus_core.dart' show Json;

import 'code-scope.dart';
import 'contrast.dart';
import 'look.dart';

const _black = Color(0xFF000000);
const _white = Color(0xFFFFFFFF);

const _samples = {
  CodeScope.keyword: ['storage.type', 'keyword'],
  CodeScope.control: ['keyword.control.flow', 'keyword'],
  CodeScope.type: ['entity.name.type', 'entity.name.type.class', 'support.type', 'support.class'],
  CodeScope.function: ['entity.name.function', 'support.function'],
  CodeScope.variable: ['variable.other.readwrite'],
  CodeScope.property: ['variable.other.property', 'variable.other.object.property'],
  CodeScope.constant: ['variable.other.constant', 'constant.other'],
  CodeScope.self: ['variable.language.this'],
  CodeScope.string: ['string.quoted.single'],
  CodeScope.regexp: ['string.regexp'],
  CodeScope.number: ['constant.numeric'],
  CodeScope.literal: ['constant.language'],
  CodeScope.key: ['support.type.property-name.json', 'meta.object-literal.key'],
  CodeScope.decorator: ['meta.decorator', 'entity.name.function.decorator'],
  CodeScope.tag: ['entity.name.tag'],
  CodeScope.attribute: ['entity.other.attribute-name'],
  CodeScope.comment: ['comment.line'],
  CodeScope.heading: ['markup.heading', 'entity.name.section'],
};

Look lookOf(Json theme, {required bool isDark, Color? gold}) {
  final colors = theme['colors']! as Json;
  final room = _read(colors['editor.background']! as String);
  Color? painted(String name, {Color? on}) => switch (colors[name]) {
    final String color => Color.alphaBlend(_read(color), on ?? room),
    _ => null,
  };

  final extreme = isDark ? _white : _black;
  final ink = painted('editor.foreground')!;
  Color clear(Color color, double contrast, {Color? on}) =>
      color.standingOutFrom(on ?? room, contrast, towards: extreme);

  final raised = painted('input.background')!.standingOutFrom(ink, 3.5, towards: room);
  final yellow = gold ?? painted('charts.yellow') ?? painted('terminal.ansiYellow')!;
  final tile = mix(room, ink, 0.24);
  final light = clear(clear(yellow, 2), 1.25, on: tile);
  final blue = painted('terminal.ansiBlue')!;
  final red = painted('terminal.ansiRed')!;
  final green = painted('terminal.ansiGreen')!;
  final selection = painted('editor.selectionBackground')!;
  final outline = painted('contrastBorder');

  return Look(
    isDark: isDark,
    room: room,
    raised: raised,
    side: painted('sideBar.background')!.standingOutFrom(ink, 4, towards: room),
    hover: clear(painted('list.hoverBackground', on: raised)!, 1.1, on: raised),
    chip: mix(room, ink, 0.18),
    rule: outline ?? _border(painted('panel.border'), room, ink, share: 0.13),
    edge: outline ?? _border(painted('input.border'), room, ink, share: 0.26),
    shadow: _black.withValues(alpha: isDark ? 0.4 : 0.18),
    ink: ink,
    inkSoft: clear(mix(room, ink, 0.76), 4.5),
    inkFaint: clear(painted('editorLineNumber.foreground')!, 3),
    danger: clear(red, 4),
    gold: light,
    goldInk: clear(light, 4.5),
    onGold: contrastOf(light, _black) > contrastOf(light, _white) ? _black : _white,
    veil: room.withValues(alpha: isDark ? 0.64 : 0.68),
    band: room.standingOutFrom(room, isDark ? 1.25 : 1.16, towards: light),
    pointBand: contrastOf(selection, ink) < 3 ? mix(room, blue, 0.4) : clear(selection, 1.15),
    pointEdge: clear(blue, 3),
    companion: clear(ink, 4.5),
    person: clear(mix(blue, ink, 0.3), 5),
    tile: tile,
    changed: clear(clear(mix(red, yellow, 0.62), 3), 1.25, on: tile),
    reviewed: clear(clear(green, 3), 1.25, on: tile),
    stories: [
      for (final color in [
        red,
        green,
        painted('terminal.ansiMagenta')!,
        painted('terminal.ansiCyan')!,
        mix(red, yellow, 0.5),
        blue,
      ])
        clear(color, 3),
    ],
    code: {
      for (final MapEntry(key: scope, value: style) in _codeOf(
        theme['tokenColors']! as List<Object?>,
      ).entries)
        scope: style.copyWith(color: clear(style.color!, 3)),
    },
  );
}

Color _border(Color? painted, Color room, Color ink, {required double share}) {
  final quiet = mix(room, ink, share);
  if (painted == null) return quiet;
  final strength = contrastOf(painted, room) / contrastOf(quiet, room);
  return strength < 0.7 || strength > 1.5 ? quiet : painted;
}

Color _read(String code) {
  final digits = code.substring(1);
  final full = digits.length < 6
      ? [for (final digit in digits.split('')) digit * 2].join()
      : digits;
  final value = int.parse(full.length == 6 ? '${full}FF' : full, radix: 16);
  return Color((value & 0xFF) << 24 | value >> 8);
}

typedef _Rule = ({String scope, Json settings});

Map<CodeScope, TextStyle> _codeOf(List<Object?> tokenColors) {
  final rules = <_Rule>[
    for (final rule in tokenColors.cast<Json>())
      for (final scope in (rule['scope']! as List<Object?>).cast<String>())
        (scope: scope, settings: rule['settings']! as Json),
  ];
  return {
    for (final MapEntry(key: scope, value: samples) in _samples.entries)
      scope: ?samples.map((sample) => _styleOf(sample, rules)).nonNulls.firstOrNull,
  };
}

TextStyle? _styleOf(String scope, List<_Rule> rules) {
  String? color;
  String? font;
  var (colorDepth, fontDepth) = (0, 0);
  for (final (scope: selector, :settings) in rules) {
    if (scope != selector && !scope.startsWith('$selector.')) continue;
    final depth = selector.length;
    if (settings['foreground'] case final String foreground when depth >= colorDepth) {
      (color, colorDepth) = (foreground, depth);
    }
    if (settings['fontStyle'] case final String style when depth >= fontDepth) {
      (font, fontDepth) = (style, depth);
    }
  }
  if (color == null) return null;
  return TextStyle(
    color: _read(color),
    fontStyle: font != null && font.contains('italic') ? FontStyle.italic : null,
    fontWeight: font != null && font.contains('bold') ? FontWeight.w600 : null,
    decoration: font != null && font.contains('underline') ? TextDecoration.underline : null,
  );
}
