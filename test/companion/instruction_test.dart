import 'package:flutter_test/flutter_test.dart';
import 'package:obelus/language/language.dart';
import 'package:obelus/companion/instruction.dart';
import 'package:obelus/companion/review-tools.dart';
import 'package:obelus_core/obelus_core.dart';

import '../support/app_fixture.dart';

void main() {
  test('calls every tool by the name that Claude has to use', () async {
    final app = await AppFixture.start();
    addTearDown(app.end);
    final names = {
      for (final tool in app.container.read(reviewToolsProvider).desk.tools) tool.name,
    };
    final instructions = companionInstructions(Language.turkish, Assistant.claude);

    final called = RegExp(r'mcp__obelus__(\w+)').allMatches(instructions).map((match) => match[1]);
    expect(called, isNotEmpty);
    expect(called.toSet().difference(names), isEmpty);

    final shortened = RegExp(
      '(?<!mcp__obelus__)\\b(${names.where((name) => name.contains('_')).join('|')})\\b',
    );
    expect(shortened.allMatches(instructions).map((match) => match[0]), isEmpty);
    expect(
      companionInstructions(Language.turkish, Assistant.gemini),
      instructions.replaceAll('mcp__obelus__', ''),
    );
  });
}
