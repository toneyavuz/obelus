import 'package:obelus_core/obelus_core.dart' show Assistant;

final identifier = RegExp(r'\p{L}[\p{L}\p{N}_]*', unicode: true);
final _partBorder = RegExp(
  r'_+|(?<=[\p{Ll}\p{N}])(?=\p{Lu})|(?<=\p{Lu})(?=\p{Lu}\p{Ll})',
  unicode: true,
);

List<String> nameParts(String name) =>
    name.split(_partBorder).where((part) => part.isNotEmpty).toList();

const _shortestHint = 4;
const _hintLimit = 100;
final _companions = [for (final assistant in Assistant.values) assistant.label];

List<String> hintsOf(List<String> lines, int line) {
  final distances = <String, int>{};
  for (final (index, text) in lines.indexed) {
    final distance = (index + 1 - line).abs();
    for (final match in identifier.allMatches(text)) {
      final name = match[0]!;
      final parts = nameParts(name);
      for (final word in parts.length > 1 ? [name, ...parts] : parts) {
        final known = distances[word];
        if (word.length >= _shortestHint && (known == null || distance < known)) {
          distances[word] = distance;
        }
      }
    }
  }
  final nearest = [for (final (order, entry) in distances.entries.indexed) (order, entry)]
    ..sort((left, right) {
      final byDistance = left.$2.value.compareTo(right.$2.value);
      return byDistance != 0 ? byDistance : left.$1.compareTo(right.$1);
    });
  return [..._companions, ...nearest.map((ranked) => ranked.$2.key)].take(_hintLimit).toList();
}
