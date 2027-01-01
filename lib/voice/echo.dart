import 'similarity.dart';
import 'turkish-case.dart';

const _nearWord = 0.7;
const _echoShare = 0.6;
final _word = RegExp(r'\p{Script=Han}|[\p{L}\p{M}\p{N}]+', unicode: true);

bool isEcho(String heard, String said, String locale) {
  final words = _wordsOf(heard, locale);
  if (words.isEmpty) return true;
  final spoken = _wordsOf(said, locale).toSet();
  final known = words.where(
    (word) => spoken.contains(word) || spoken.any((other) => similarity(word, other) >= _nearWord),
  );
  return known.length >= words.length * _echoShare;
}

List<String> _wordsOf(String text, String locale) =>
    _word.allMatches(lowerCaseIn(text, locale)).map((match) => match[0]!).toList();
