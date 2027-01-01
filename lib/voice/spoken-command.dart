import 'grammar.dart';
import 'turkish-case.dart';

final _notSpoken = RegExp(r'[^\p{L}\p{M}\p{N}]+', unicode: true);

VoiceCommand? commandIn(List<String> readings, Grammar grammar) {
  final phrases = {for (final reading in readings) _wordsOf(reading, grammar.locale)};
  for (final MapEntry(key: command, value: wordings) in grammar.commands.entries) {
    if (wordings.any((wording) => phrases.contains(_wordsOf(wording, grammar.locale)))) {
      return command;
    }
  }
  return null;
}

String _wordsOf(String text, String locale) =>
    lowerCaseIn(text, locale).split(_notSpoken).where((word) => word.isNotEmpty).join(' ');
