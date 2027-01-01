import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:obelus/language/language.dart';
import 'package:obelus/companion/companion.dart';
import 'package:obelus/companion/review-tools.dart';
import 'package:obelus/project/project-provider.dart';
import 'package:obelus/reading/reading-provider.dart';
import 'package:obelus/reading/reading.dart';
import 'package:obelus/setting/setting-store.dart';
import 'package:obelus/walk/performer.dart';
import 'package:obelus/walk/walk.dart';
import 'package:obelus_core/obelus_core.dart';
import 'package:path/path.dart' as p;

void main() {
  test('talks with a real assistant and writes down what a person would see and hear', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    HttpOverrides.global = null;
    final environment = Platform.environment;
    final folder = environment['TALK_PROJECT'] ?? Directory.current.path;
    final assistant = Assistant.values.byName(environment['TALK_ASSISTANT'] ?? 'claude');
    final phrases = (environment['TALK_SAY'] ?? 'go on').split('|');
    final data = await Directory.systemTemp.createTemp('obelus-talk-');
    final shelf = await ProjectShelf.open(data.path);
    final container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        settingsProvider.overrideWith(
          () => SettingStore(
            JsonFile(p.join(data.path, 'settings.json')),
            Settings(language: Language.of(environment['TALK_LANGUAGE']), assistant: assistant),
          ),
        ),
        shelfProvider.overrideWithValue(shelf),
      ],
    );
    final watch = Stopwatch()..start();
    void write(String text) {
      final seconds = (watch.elapsedMilliseconds / 1000).toStringAsFixed(1);
      debugPrint('${seconds.padLeft(6)}  $text');
    }

    container
      ..listen(readingProvider, (_, _) {})
      ..listen(shownContentProvider, (_, _) {})
      ..listen(companionProvider, (_, _) {})
      ..listen(openPathProvider, (_, path) => write('  [file $path]'))
      ..listen(companionLightProvider, (_, light) => write('  [light $light]'))
      ..listen(exampleValuesProvider, (_, values) => write('  [values $values]'))
      ..listen(roomProvider, (_, state) => write('  [room ${state.room.name}]'))
      ..listen(notesProvider, (_, notes) => write('  [notes ${notes.map((note) => note.text)}]'))
      ..listen(walkProvider, (_, walk) {
        if (walk == null) return;
        final stops = walk.story.stops.map((stop) => stop.title).join(' → ');
        write('  [walk ${walk.story.title}: $stops, at ${walk.index + 1}]');
      })
      ..listen(performerProvider.select((performance) => performance.sentence), (_, sentence) {
        if (sentence != null) write('${assistant.label}: $sentence');
      });
    final server = await ToolServer.start(
      data.path,
      onShow: (_) async {},
      tools: container.read(reviewToolsProvider).desk,
      port: 0,
    );
    container.read(toolAccessProvider.notifier).keep(server.toolAccess);
    await container.read(projectOpenerProvider.notifier).open(folder);
    await container.read(deskProvider.future);

    Future<void> hearOut(void Function(Companion companion) act) async {
      watch.reset();
      act(container.read(companionProvider.notifier));
      do {
        await Future<void>.delayed(const Duration(milliseconds: 50));
      } while (container.read(companionProvider).isThinking ||
          container.read(performerProvider).sentence != null);
      expect(container.read(companionProvider).problem, isNull);
    }

    await hearOut((companion) => companion.begin());
    for (final phrase in phrases) {
      debugPrint('\nPerson: $phrase');
      await hearOut((companion) => companion.say(phrase));
    }
    container.dispose();
    await server.close();
    await shelf.close();
    await data.delete(recursive: true);
  }, timeout: const Timeout(Duration(minutes: 10)));
}
