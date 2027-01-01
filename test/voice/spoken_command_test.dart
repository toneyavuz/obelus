import 'package:flutter_test/flutter_test.dart';
import 'package:obelus/voice/english-grammar.dart';
import 'package:obelus/voice/grammar.dart';
import 'package:obelus/voice/spoken-command.dart';
import 'package:obelus/voice/turkish-grammar.dart';

void main() {
  test('understands the few commands that need no thinking', () {
    expect(commandIn(['Aşağı.'], turkishGrammar), VoiceCommand.scrollDown);
    expect(commandIn(['Microfon', 'MİKROFONU KAPAT!'], turkishGrammar), VoiceCommand.stopListening);
    expect(commandIn(['Scroll down.'], englishGrammar), VoiceCommand.scrollDown);
  });

  test('leaves everything else to Claude', () {
    expect(commandIn(['Aşağıdaki satır ne yapıyor?'], turkishGrammar), isNull);
    expect(commandIn(['…'], turkishGrammar), isNull);
  });
}
