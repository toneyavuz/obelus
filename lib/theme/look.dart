import 'package:flutter/widgets.dart';

import 'code-scope.dart';
import 'look-scope.dart';
import 'type.dart';

Map<CodeScope, TextStyle> _codeStyles({
  required Color keyword,
  required Color name,
  required Color string,
  required Color label,
  required Color value,
  required Color remark,
}) => {
  for (final scope in [CodeScope.keyword, CodeScope.control]) scope: TextStyle(color: keyword),
  for (final scope in [CodeScope.type, CodeScope.function, CodeScope.tag])
    scope: TextStyle(color: name),
  for (final scope in [CodeScope.string, CodeScope.regexp]) scope: TextStyle(color: string),
  for (final scope in [CodeScope.key, CodeScope.decorator, CodeScope.attribute])
    scope: TextStyle(color: label),
  for (final scope in [CodeScope.number, CodeScope.literal, CodeScope.self, CodeScope.constant])
    scope: TextStyle(color: value),
  CodeScope.comment: TextStyle(color: remark),
  CodeScope.heading: const TextStyle(fontWeight: Type.semibold),
};

final class Look {
  const Look({
    required this.isDark,
    required this.room,
    required this.raised,
    required this.side,
    required this.hover,
    required this.chip,
    required this.rule,
    required this.edge,
    required this.shadow,
    required this.ink,
    required this.inkSoft,
    required this.inkFaint,
    required this.danger,
    required this.gold,
    required this.goldInk,
    required this.onGold,
    required this.veil,
    required this.band,
    required this.pointBand,
    required this.pointEdge,
    required this.companion,
    required this.person,
    required this.tile,
    required this.changed,
    required this.reviewed,
    required this.stories,
    required this.code,
  });

  final bool isDark;
  final Color room;
  final Color raised;
  final Color side;
  final Color hover;
  final Color chip;
  final Color rule;
  final Color edge;
  final Color shadow;
  final Color ink;
  final Color inkSoft;
  final Color inkFaint;
  final Color danger;
  final Color gold;
  final Color goldInk;
  final Color onGold;
  final Color veil;
  final Color band;
  final Color pointBand;
  final Color pointEdge;
  final Color companion;
  final Color person;
  final Color tile;
  final Color changed;
  final Color reviewed;
  final List<Color> stories;
  final Map<CodeScope, TextStyle> code;

  static const onDanger = Color(0xFFFFFFFF);
  static const scrim = Color(0x66060A10);

  Color storyColor(int index) => stories[index % stories.length];

  List<BoxShadow> get raisedShadow => [
    BoxShadow(color: shadow, offset: const Offset(0, 10), blurRadius: 28),
  ];

  static final night = Look(
    isDark: true,
    room: const Color(0xFF17212D),
    raised: const Color(0xFF202D3B),
    side: const Color(0xFF202D3B),
    hover: const Color(0xFF2A3848),
    chip: const Color(0xFF37485C),
    rule: const Color(0xFF2E3D4E),
    edge: const Color(0xFF3D4F64),
    shadow: const Color(0x66000000),
    ink: const Color(0xFFE9EEF5),
    inkSoft: const Color(0xFFA3B0C1),
    inkFaint: const Color(0xFF718096),
    danger: const Color(0xFFE5695D),
    gold: const Color(0xFFE8B84A),
    goldInk: const Color(0xFFE8B84A),
    onGold: const Color(0xFF231A05),
    veil: const Color(0xA317212D),
    band: const Color(0xFF2A3848),
    pointBand: const Color(0xFF1F3C59),
    pointEdge: const Color(0xFF7FB6EC),
    companion: const Color(0xFFFFE2A3),
    person: const Color(0xFFA9D0F5),
    tile: const Color(0xFF3C4E64),
    changed: const Color(0xFFFF8A4C),
    reviewed: const Color(0xFF4FBF8B),
    stories: const [
      Color(0xFFFF8F78),
      Color(0xFF6BD3AF),
      Color(0xFFBBA3FF),
      Color(0xFFD3DE6C),
      Color(0xFFF79BC8),
      Color(0xFF63C9DD),
    ],
    code: _codeStyles(
      keyword: const Color(0xFFF28BA0),
      name: const Color(0xFF8DB4F7),
      string: const Color(0xFF7DD0A6),
      label: const Color(0xFFC6A5F2),
      value: const Color(0xFFE8BE6E),
      remark: const Color(0xFF8F99AB),
    ),
  );

  static final day = Look(
    isDark: false,
    room: const Color(0xFFF4F6F9),
    raised: const Color(0xFFFFFFFF),
    side: const Color(0xFFFFFFFF),
    hover: const Color(0xFFE6EBF1),
    chip: const Color(0xFFDCE3EB),
    rule: const Color(0xFFDFE5EC),
    edge: const Color(0xFFC5CEDA),
    shadow: const Color(0x2E0F121A),
    ink: const Color(0xFF1C2633),
    inkSoft: const Color(0xFF4A5768),
    inkFaint: const Color(0xFF6C7889),
    danger: const Color(0xFFC0392F),
    gold: const Color(0xFFE0A62B),
    goldInk: const Color(0xFF8A5A00),
    onGold: const Color(0xFF231A05),
    veil: const Color(0xADF4F6F9),
    band: const Color(0xFFFFEDBA),
    pointBand: const Color(0xFFD9E9F9),
    pointEdge: const Color(0xFF2B6FB3),
    companion: const Color(0xFF6D4600),
    person: const Color(0xFF1D5A97),
    tile: const Color(0xFFBAC5D3),
    changed: const Color(0xFFD2571B),
    reviewed: const Color(0xFF12805C),
    stories: const [
      Color(0xFFC6452B),
      Color(0xFF12805C),
      Color(0xFF6A4BC4),
      Color(0xFF6E7A00),
      Color(0xFFB5377D),
      Color(0xFF0B7A90),
    ],
    code: _codeStyles(
      keyword: const Color(0xFFA8203F),
      name: const Color(0xFF1D4E9E),
      string: const Color(0xFF1C6B47),
      label: const Color(0xFF6A3CA6),
      value: const Color(0xFF8A5200),
      remark: const Color(0xFF667085),
    ),
  );

  static Look of(BuildContext context) => LookScope.of(context).look;
}
