import 'package:flutter_test/flutter_test.dart';
import 'package:obelus/companion/companion.dart';
import 'package:obelus/voice/hearing.dart';
import 'package:obelus/walk/cue.dart';
import 'package:obelus/walk/performer.dart';
import 'package:obelus/walk/telling.dart';
import 'package:obelus/walk/walk.dart';
import 'package:obelus_core/obelus_core.dart';

import '../../packages/obelus_core/test/support/project_fixture.dart';
import '../support/app_fixture.dart';

const main_ = Stop(path: 'src/main.ts', title: 'main', lines: LineRange(1, 2));
const sale = Stop(path: 'src/sale.ts', title: 'sale');

void main() {
  late AppFixture app;

  Performer performer() => app.container.read(performerProvider.notifier);

  LineRange? light() => app.container.read(companionLightProvider);

  setUp(() async {
    app = await AppFixture.start();
    await app.project('shop', {'src/main.ts': 'open();\nclose();\n', 'src/sale.ts': 'one\ntwo\n'});
    await app.container.read(hearingProvider.notifier).start('tr-TR');
    app.hearing.told.clear();
  });

  tearDown(() => app.end());

  test('moves on only when the words are out', () async {
    performer()
      ..add(const Arrive(main_))
      ..add(const Speak('Burada açılıyor. Sonra kapanıyor.', lines: LineRange.single(1)))
      ..add(const Arrive(sale))
      ..add(const Speak('Burası satış.', lines: LineRange.single(2), values: {2: '90'}));
    await until(() => app.voice.spoken.length == 1);
    expect((app.openPath, light()), ('src/main.ts', const LineRange.single(1)));
    app.voice.finish();
    await until(() => app.voice.spoken.length == 2);
    expect(app.openPath, 'src/main.ts');
    app.voice.finish();
    await until(() => app.voice.spoken.length == 3);
    expect((app.openPath, light()), ('src/sale.ts', const LineRange.single(2)));
    expect(app.container.read(exampleValuesProvider), {2: '90'});
    expect(app.voice.spoken, ['Burada açılıyor.', 'Sonra kapanıyor.', 'Burası satış.']);
  });

  test('takes the person back to the file it speaks about', () async {
    performer()
      ..add(const Arrive(main_))
      ..add(const Speak('Bir.', path: 'src/main.ts', lines: LineRange.single(1)))
      ..add(const Speak('İki.', path: 'src/main.ts', lines: LineRange.single(2)));
    await until(() => app.voice.spoken.length == 1);
    app.reading.open('src/sale.ts');
    app.voice.finish();
    await until(() => app.voice.spoken.length == 2);
    expect((app.openPath, light()), ('src/main.ts', const LineRange.single(2)));
  });

  test('speaks to a person whose microphone is off', () async {
    app.hearing.stop();
    performer().add(const Speak('Bir. İki.'));
    await until(() => app.voice.spoken.length == 1);
    expect(app.container.read(performerProvider).isSilent, isFalse);
    app.voice.finish();
    await until(() => app.voice.spoken.length == 2);
    app.voice.finish();
    await until(() => !app.container.read(performerProvider).isRunning);
    expect(app.hearing.told.last, 'off');
  });

  test('has the coming sentences prepared, amounts in words', () async {
    performer()
      ..add(const Speak('`markClosed()` 42.000 TL yazıyor.'))
      ..add(const Speak('Sonra bitiyor.'));
    await until(() => app.voice.spoken.isNotEmpty);
    expect(app.voice.prepared, ['mark Closed kırk iki bin lira yazıyor.', 'Sonra bitiyor.']);
    expect(app.container.read(performerProvider).sentence, '`markClosed()` 42.000 TL yazıyor.');
  });

  test('never speaks or shows a semicolon', () async {
    performer().add(const Speak('Tutar burada toplanıyor; işlem sonra açılıyor.'));
    await until(() => app.voice.spoken.length == 1);
    app.voice.finish();
    await until(() => app.voice.spoken.length == 2);
    expect(app.voice.spoken, ['Tutar burada toplanıyor.', 'İşlem sonra açılıyor.']);
    expect(
      app.container.read(performerProvider).text,
      'Tutar burada toplanıyor. İşlem sonra açılıyor.',
    );
  });

  test('knows where the words that are still to come will be', () {
    expect(performer().scriptPath, isNull);
    performer()
      ..add(const Arrive(main_))
      ..add(const Arrive(sale));
    expect(performer().scriptPath, 'src/sale.ts');
  });

  test('throws the rest away when it is cut', () async {
    performer()
      ..add(const Speak('Bir. İki.'))
      ..add(const Arrive(sale));
    await until(() => app.voice.spoken.length == 1);
    performer().clear();
    await until(() => app.hearing.told.last == 'listening');
    expect(app.voice.spoken, ['Bir.']);
    expect(app.openPath, isNull);
  });

  test('goes on with the words on the screen when no voice can be found', () async {
    app.voice.isMute = true;
    performer().add(const Speak('Bir. İki.'));
    await until(() => app.performed.length == 2);
    expect(app.performed, ['Bir.', 'İki.']);
    await until(() => app.hearing.told.last == 'listening');
    expect(app.container.read(performerProvider).isSilent, isTrue);
  });

  test('makes nobody wait for words that are only read, but gives the light its time', () async {
    app.voice.isMute = true;
    app.readingPace = 1000;
    performer()
      ..add(const Speak('Bakıyorum.'))
      ..add(const Arrive(main_))
      ..add(const Speak('Bir. İki.', path: 'src/main.ts', lines: LineRange.single(1)))
      ..add(const Speak('Üç.'))
      ..add(const Speak('Dört.', path: 'src/main.ts', lines: LineRange.single(2)));
    await until(() => app.performed.length == 4);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(app.container.read(performerProvider).remarks, [
      (text: 'Bakıyorum.', place: null),
      (text: 'Bir.', place: (path: 'src/main.ts', lines: const LineRange.single(1))),
      (text: 'İki.', place: (path: 'src/main.ts', lines: const LineRange.single(1))),
      (text: 'Üç.', place: null),
    ]);
    expect(light(), const LineRange.single(1));
  });

  test('tells how long the light stays, and moves on earlier when the person wants to', () async {
    app.voice.isMute = true;
    app.readingPace = 1000;
    NextStep? next() => app.container.read(performerProvider).next;
    performer().add(const Speak('Bir.', path: 'src/main.ts', lines: LineRange.single(1)));
    await until(() => light() != null);
    expect(next(), isNull);
    performer().add(const Speak('İki.', path: 'src/main.ts', lines: LineRange.single(2)));
    expect(next()!.wait, greaterThan(const Duration(minutes: 1)));
    performer().goOn();
    await until(() => light() == const LineRange.single(2));
    expect(next(), isNull);
  });

  test('waits with the rest while the person looks at earlier lines again', () async {
    app.voice.isMute = true;
    app.readingPace = 0.1;
    NextStep? next() => app.container.read(performerProvider).next;
    performer()
      ..add(const Speak('Bir.', path: 'src/main.ts', lines: LineRange.single(1)))
      ..add(const Speak('İki.', path: 'src/main.ts', lines: LineRange.single(2)));
    await until(() => light() == const LineRange.single(2));
    performer().add(const Speak('Üç.', path: 'src/sale.ts', lines: LineRange.single(1)));
    await performer().lookAgain((path: 'src/main.ts', lines: const LineRange.single(1)));
    await Future<void>.delayed(const Duration(milliseconds: 400));
    expect((app.openPath, light()), ('src/main.ts', const LineRange.single(1)));
    expect(next(), (wait: null));

    performer().goOn();
    await until(() => app.openPath == 'src/sale.ts');
    expect(app.performed, ['Bir.', 'İki.', 'Üç.']);
    expect(next(), isNull);
  });

  test('waits too when the rest comes only while the person is looking', () async {
    app.voice.isMute = true;
    performer().add(const Speak('Bir.', path: 'src/main.ts', lines: LineRange.single(1)));
    await until(() => light() != null);
    await performer().lookAgain((path: 'src/main.ts', lines: const LineRange.single(1)));
    performer().add(const Speak('İki.', path: 'src/main.ts', lines: LineRange.single(2)));
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(light(), const LineRange.single(1));
    performer().goOn();
    await until(() => light() == const LineRange.single(2));
  });

  test('gives words that come late their time as well', () async {
    app.voice.isMute = true;
    app.readingPace = 0.02;
    performer().add(const Speak('Bir.', path: 'src/main.ts', lines: LineRange.single(1)));
    await Future<void>.delayed(const Duration(milliseconds: 300));
    performer()
      ..add(Speak('Bu arada başka bir yere de baktım. ' * 3))
      ..add(const Speak('İki.', path: 'src/main.ts', lines: LineRange.single(2)));
    await until(() => app.performed.length == 4);
    expect(light(), const LineRange.single(1));
    await until(() => light() == const LineRange.single(2));
  });

  test('leaves the light at once when the person wants to go elsewhere', () async {
    app.voice.isMute = true;
    app.readingPace = 1000;
    performer().add(const Speak('Bir.', path: 'src/main.ts', lines: LineRange.single(1)));
    await until(() => light() != null);
    await performer().visit((path: 'src/sale.ts', lines: const LineRange.single(2)));
    expect((app.openPath, light()), ('src/sale.ts', const LineRange.single(2)));
    performer()
      ..beginTurn()
      ..add(const Arrive(main_));
    await until(() => app.openPath == 'src/main.ts');
  });

  test('lets the person finish before it speaks', () async {
    app.hearing.hearPartly('bir de şu');
    performer().add(const Speak('Tamam.'));
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(app.voice.spoken, isEmpty);
    app.hearing.hearPartly('');
    await until(() => app.voice.spoken.length == 1);
  });

  group('the telling', () {
    Telling telling() => app.container.read(performerProvider).telling;

    Future<void> hear(String sentence) async {
      await until(() => app.voice.spoken.lastOrNull == sentence);
    }

    Future<void> tellAll() async {
      performer()
        ..add(const Arrive(main_))
        ..add(const Speak('Bir.', path: 'src/main.ts', lines: LineRange.single(1)))
        ..add(const Arrive(sale))
        ..add(const Speak('İki. Üç.', path: 'src/sale.ts', lines: LineRange.single(2)))
        ..add(const Speak('Tamam mı?'));
      await hear('Bir.');
    }

    test('shows its steps and its length before the words are out', () async {
      await tellAll();
      await until(() => !telling().sentences.last.shape.isAwaited);
      expect(
        [for (final step in telling().steps) (step.start, step.end)],
        [(0, 1), (1, 3), (3, 4)],
      );
      expect(telling().length, const Duration(seconds: 8));
      expect(telling().sentences.last.isQuestion, isTrue);
      expect(telling().at, 0);
      app.voice.finish();
      await hear('İki.');
      expect(telling().at, 1);
      expect(telling().lengthBefore, const Duration(seconds: 2));
    });

    test('goes back to the sentence before, with its file and its light', () async {
      await tellAll();
      app.voice.finish();
      await hear('İki.');
      expect(app.openPath, 'src/sale.ts');
      performer().tellSentenceBefore();
      await hear('Bir.');
      expect((app.openPath, light()), ('src/main.ts', const LineRange.single(1)));
      app.voice.finish();
      await hear('İki.');
      expect((app.openPath, light()), ('src/sale.ts', const LineRange.single(2)));
    });

    test('begins the sentence anew when it has been going for a while', () async {
      await tellAll();
      app.voice.finish();
      await hear('İki.');
      app.voice.position = const Duration(seconds: 2);
      performer().tellSentenceBefore();
      await until(() => app.voice.spoken.length == 3);
      expect(app.voice.spoken, ['Bir.', 'İki.', 'İki.']);
    });

    test('returns to the code when the person picks a sentence that has no lines', () async {
      await tellAll();
      performer().tellFrom(3);
      await hear('Tamam mı?');
      expect((app.openPath, light()), ('src/sale.ts', const LineRange.single(2)));
    });

    test('rests while it is paused and keeps what comes meanwhile', () async {
      await tellAll();
      performer().pause();
      await until(() => !app.container.read(performerProvider).isRunning);
      performer().add(const Speak('Dört.'));
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(app.voice.spoken, ['Bir.']);
      expect(telling().sentences, hasLength(5));
      performer().resume();
      await until(() => app.voice.spoken.length == 2);
      expect(app.voice.spoken.last, 'Bir.');
      for (final next in ['İki.', 'Üç.', 'Tamam mı?', 'Dört.']) {
        app.voice.finish();
        await hear(next);
      }
    });

    test('is written down whole when the person skips a part', () async {
      app.voice.isInstant = true;
      performer()
        ..add(const Speak('Bir. İki. Üç.'))
        ..tellFrom(2);
      await until(() => telling().isOver && !app.container.read(performerProvider).isRunning);
      expect(app.voice.spoken, ['Üç.']);
      expect(app.container.read(companionProvider).lines.single.text, 'Bir. İki. Üç.');
    });

    test('is written down once, however often it is heard', () async {
      app.voice.isInstant = true;
      performer().add(const Speak('Bir. İki.'));
      await until(() => telling().isOver && !app.container.read(performerProvider).isRunning);
      performer().tellFrom(1);
      await until(() => app.voice.spoken.length == 3);
      performer().repeat();
      await until(() => app.voice.spoken.length == 5);
      final lines = app.container.read(companionProvider).lines;
      expect([for (final line in lines) line.text], ['Bir. İki.']);
    });
  });
}
