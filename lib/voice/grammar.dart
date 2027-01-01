import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../language/language-provider.dart';
import 'grammar-catalog.dart';

enum VoiceCommand { scrollDown, scrollUp, stopListening, sayAgain, pause, resume }

final class Grammar {
  const Grammar({
    required this.locale,
    required this.commands,
    this.speakAmounts = _leaveAsWritten,
  });

  final String locale;
  final Map<VoiceCommand, List<String>> commands;
  final String Function(String text) speakAmounts;

  static String _leaveAsWritten(String text) => text;
}

final grammarProvider = Provider<Grammar>((ref) => grammars[ref.watch(languageProvider)]!);
