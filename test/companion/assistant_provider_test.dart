import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:obelus/companion/assistant-provider.dart';
import 'package:obelus_core/obelus_core.dart';
import 'package:path/path.dart' as p;

void main() {
  test('looks the models up once, also when the login is read again', () async {
    final folder = await Directory.systemTemp.createTemp('obelus-models-');
    addTearDown(() => folder.delete(recursive: true));
    final program = p.join(folder.path, 'agy');
    await File(program).writeAsString(r'''#!/bin/sh
echo "$1" >> "$(dirname "$0")/asked"
if [ "$1" = models ]; then printf 'gemini-4-neon-low\tGemini Neon (Low)\n'
else echo 'Signed in as ada (Google OAuth).'; fi
''');
    await Process.run('chmod', ['+x', program]);
    final container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        programsProvider.overrideWith((ref) => {Assistant.gemini: program}),
      ],
    );
    addTearDown(container.dispose);
    final models = modelsProvider(Assistant.gemini);
    expect((await container.read(models.future)).single.name, 'Gemini Neon');
    await container.refresh(loginProvider(Assistant.gemini).future);
    expect((await container.read(models.future)).single.name, 'Gemini Neon');
    expect(await File(p.join(folder.path, 'asked')).readAsLines(), ['login', 'models', 'login']);
  }, skip: Platform.isWindows);
}
