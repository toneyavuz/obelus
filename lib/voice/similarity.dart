import 'dart:math';

const _vowels = 'aeıioöuü';
const _faintConsonants = 'hy';

const _soundGroups = [
  ('aeıi', 0.3),
  ('ıiuü', 0.3),
  ('oöuü', 0.3),
  ('sz', 0.2),
  ('sş', 0.3),
  ('cçş', 0.3),
  ('bp', 0.2),
  ('dt', 0.2),
  ('gk', 0.2),
  ('fv', 0.3),
  ('mn', 0.4),
];

final Map<String, double> _nearSounds = Map.unmodifiable({
  for (final (group, cost) in _soundGroups)
    for (final left in group.split(''))
      for (final right in group.split('')) left + right: cost,
});

double _swapCost(String left, String right) {
  if (left == right) return 0;
  final near = _nearSounds[left + right];
  if (near != null) return near;
  return _vowels.contains(left) && _vowels.contains(right) ? 0.7 : 1;
}

double _dropCost(String letter) =>
    _vowels.contains(letter) || _faintConsonants.contains(letter) ? 0.6 : 1;

List<String> _lettersOf(String word) => [for (final rune in word.runes) String.fromCharCode(rune)];

double similarity(String left, String right) {
  final others = _lettersOf(right);
  var row = <double>[0];
  for (final letter in others) {
    row.add(row.last + _dropCost(letter));
  }
  for (final letter in _lettersOf(left)) {
    final next = <double>[row.first + _dropCost(letter)];
    for (final (index, other) in others.indexed) {
      next.add(
        min(
          row[index] + _swapCost(letter, other),
          min(row[index + 1] + _dropCost(letter), next[index] + _dropCost(other)),
        ),
      );
    }
    row = next;
  }
  return 1 - row.last / max(max(left.length, right.length), 1);
}
