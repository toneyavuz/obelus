import 'dart:math';

import 'package:obelus_core/obelus_core.dart';
import 'package:test/test.dart';

void main() {
  List<(int, int, String)> changes(String before, String after) => [
    for (final change in changesBetween(before.split(''), after.split('')))
      (change.at, change.count, change.before.join()),
  ];

  test('finds lines that came, went and were replaced', () {
    expect(changes('abc', 'abc'), isEmpty);
    expect(changes('abc', 'abxc'), [(3, 1, '')]);
    expect(changes('abc', 'ac'), [(2, 0, 'b')]);
    expect(changes('abc', 'axc'), [(2, 1, 'b')]);
    expect(changes('abcdefg', 'xbcdyyfg'), [(1, 1, 'a'), (5, 2, 'e')]);
    expect(changes('', 'ab'), [(1, 2, '')]);
    expect(changes('ab', ''), [(1, 0, 'ab')]);
  });

  test('leads from the old text to the new one, whatever changed', () {
    final random = Random(7);
    String text() => List.generate(random.nextInt(40), (_) => 'abcd'[random.nextInt(4)]).join();
    for (var round = 0; round < 500; round++) {
      final (before, after) = (text().split(''), text().split(''));
      final rebuilt = [...after];
      for (final LineChange(:at, :count, before: old) in changesBetween(before, after).reversed) {
        rebuilt.replaceRange(at - 1, at - 1 + count, old);
      }
      expect(rebuilt, before, reason: '${before.join()} to ${after.join()}');
    }
  });

  test('takes a file that was written anew for one change', () {
    final before = [for (var line = 0; line < 4000; line++) 'old $line'];
    final after = [for (var line = 0; line < 4000; line++) 'new $line'];
    expect(changesBetween(before, after).single.count, 4000);
  });
}
