import '../voice/turkish-case.dart';

final _ending = RegExp(
  r'[。！？][”」）]*'
  r'|(?:[!?…؟।]|(?<!\d)\.)[”"’»)]*\s'
  r'|(?<=\d)\.[”"’)]*\s+(?=[^\p{Ll}\s])',
  unicode: true,
);

final _semicolon = RegExp(r';\s+');
final _plainWord = RegExp(r'^\p{Ll}+(?![\p{L}\p{N}_(/]|\.\S)', unicode: true);

List<String> withoutSemicolons(String sentence, String locale) {
  final clauses = sentence.split(_semicolon);
  return [
    for (final (index, clause) in clauses.indexed)
      [
        index > 0 && _plainWord.hasMatch(clause) ? capitalizedIn(clause, locale) : clause,
        if (index < clauses.length - 1) '.',
      ].join(),
  ];
}

final class SentenceReader {
  String _waiting = '';

  List<String> add(String text) {
    _waiting += text;
    final sentences = <String>[];
    var start = 0;
    for (final match in _ending.allMatches(_waiting)) {
      sentences.add(_waiting.substring(start, match.end).trim());
      start = match.end;
    }
    _waiting = _waiting.substring(start);
    return sentences.where((sentence) => sentence.isNotEmpty).toList();
  }

  String? finish() {
    final rest = _waiting.trim();
    _waiting = '';
    return rest.isEmpty ? null : rest;
  }
}
