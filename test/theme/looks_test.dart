import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:obelus/theme/code-scope.dart';
import 'package:obelus/theme/look.dart';
import 'package:obelus/theme/looks.dart';
import 'package:obelus/theme/theme-catalog.dart';

double contrast(Color a, Color b) {
  final (one, other) = (a.computeLuminance(), b.computeLuminance());
  return (max(one, other) + 0.05) / (min(one, other) + 0.05);
}

void main() {
  late Looks looks;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    looks = await Looks.load(rootBundle);
  });

  Color? colorOf(String theme, CodeScope scope) => looks[theme].code[scope]?.color;

  test('has the look of every theme on the list', () {
    for (final ThemeEntry(:id) in [...darkThemes, ...lightThemes]) {
      expect(looks[id].isDark, darkThemes.any((theme) => theme.id == id), reason: id);
      expect(looks[id].room.computeLuminance() < 0.18, looks[id].isDark, reason: id);
    }
  });

  test('looks like Dark Modern in VS Code', () {
    final Look(:room, :ink) = looks['dark-modern'];
    expect((room, ink), (const Color(0xFF1F1F1F), const Color(0xFFCCCCCC)));
    expect({
      for (final scope in CodeScope.values) scope: colorOf('dark-modern', scope),
    }, containsPair(CodeScope.control, const Color(0xFFC586C0)));
    expect(colorOf('dark-modern', CodeScope.keyword), const Color(0xFF569CD6));
    expect(colorOf('dark-modern', CodeScope.type), const Color(0xFF4EC9B0));
    expect(colorOf('dark-modern', CodeScope.function), const Color(0xFFDCDCAA));
    expect(colorOf('dark-modern', CodeScope.variable), const Color(0xFF9CDCFE));
    expect(colorOf('dark-modern', CodeScope.string), const Color(0xFFCE9178));
    expect(colorOf('dark-modern', CodeScope.number), const Color(0xFFB5CEA8));
    expect(colorOf('dark-modern', CodeScope.comment), const Color(0xFF6A9955));
  });

  test('looks like Dracula, slanted letters included', () {
    expect(looks['dracula'].room, const Color(0xFF282A36));
    expect(colorOf('dracula', CodeScope.control), const Color(0xFFFF79C6));
    expect(colorOf('dracula', CodeScope.function), const Color(0xFF50FA7B));
    expect(colorOf('dracula', CodeScope.string), const Color(0xFFF1FA8C));
    expect(looks['dracula'].code[CodeScope.type]?.fontStyle, FontStyle.italic);
  });

  test('can be read in every theme', () {
    for (final ThemeEntry(:id) in [...darkThemes, ...lightThemes]) {
      final look = looks[id];
      void reads(String name, Color color, Color ground, double least) =>
          expect(contrast(color, ground), greaterThanOrEqualTo(least), reason: '$id $name');
      reads('ink', look.ink, look.room, 4);
      reads('soft ink', look.inkSoft, look.room, 4);
      reads('ink on a raised place', look.ink, look.raised, 3.5);
      reads('ink at the side', look.ink, look.side, 4);
      reads('faint ink', look.inkFaint, look.room, 3);
      reads('words of Claude', look.companion, look.room, 4.5);
      reads('words of the person', look.person, look.room, 4.5);
      reads('gold words', look.goldInk, look.room, 4.5);
      reads('words on gold', look.onGold, look.gold, 4.5);
      reads('danger', look.danger, look.room, 3);
      final HSLColor(:hue) = HSLColor.fromColor(look.danger);
      expect(hue < 25 || hue > 325, isTrue, reason: '$id warns in red, not in $hue');
      final HSLColor(hue: goldHue) = HSLColor.fromColor(look.gold);
      expect(goldHue, inInclusiveRange(25, 68), reason: '$id has gold');
      reads('ink on the lit lines', look.ink, look.band, 3.5);
      reads('ink on the lines the person points at', look.ink, look.pointBand, 3);
      for (final MapEntry(key: scope, value: TextStyle(:color)) in look.code.entries) {
        if (color != null) reads(scope.name, color, look.room, 3);
      }
      reads('the point', look.pointEdge, look.room, 2.5);
      reads('a file on the map', look.tile, look.room, 1.25);
      for (final (name, color) in [('changed', look.changed), ('reviewed', look.reviewed)]) {
        reads('a $name file', color, look.room, 3);
        reads('a $name file beside others', color, look.tile, 1.2);
      }
      for (final (index, color) in look.stories.indexed) {
        reads('story $index', color, look.room, 2.5);
      }
    }
  });
}
