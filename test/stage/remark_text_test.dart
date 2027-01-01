import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:obelus/language/language.dart';
import 'package:obelus/app/app-frame.dart';
import 'package:obelus/companion/companion.dart';
import 'package:obelus/note/note-page.dart';
import 'package:obelus/setting/settings.dart';
import 'package:obelus/theme/looks.dart';
import 'package:obelus/stage/ask-line.dart';
import 'package:obelus/stage/remark-text.dart';
import 'package:obelus/stage/subtitle.dart';
import 'package:obelus/stage/talk-page.dart';
import 'package:obelus/walk/walk.dart';
import 'package:material_ui/material_ui.dart' show TextField;
import 'package:obelus_core/obelus_core.dart';

import '../support/app_fixture.dart';
import '../support/settle.dart';

const _rate = 'libs/common/src/money/rate.ts';

const _files = {
  'libs/common/src/money/round.ts': 'round();\n',
  _rate: 'open();\nclose();\n',
  'apps/shop/src/main.ts': 'open();\n',
};

void main() {
  late AppFixture app;

  RoomState room() => app.container.read(roomProvider);

  LineRange? light() => app.container.read(companionLightProvider);

  Future<void> show(WidgetTester tester, Widget page, {double readingPace = 0}) async {
    await tester.runAsync(() async {
      app = await AppFixture.start();
      app.readingPace = readingPace;
      app.voice.isMute = true;
      await app.project('shop', _files);
      await app.ask('anlat');
    });
    addTearDown(() => tester.runAsync(app.end));
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: app.container,
        child: AppFrame(
          looks: Looks.own,
          settings: const Settings(theme: 'obelus-dark'),
          language: Language.turkish,
          home: page,
        ),
      ),
    );
  }

  Future<void> hear(WidgetTester tester, String words) async {
    app.companionTalk
      ..say(words)
      ..endTurn();
    await settleUntil(tester, () => !app.container.read(companionProvider).isThinking);
  }

  Future<void> hearAbout(WidgetTester tester, Map<int, String> words) async {
    await tester.runAsync(() async {
      await app.use('open_file', {'path': _rate});
      for (final MapEntry(key: line, value: text) in words.entries) {
        await app.use('show', {'start_line': line, 'end_line': line, 'say': text});
      }
    });
    app.companionTalk.endTurn();
    await settleUntil(tester, () => app.performed.length == words.length);
  }

  Future<void> click(WidgetTester tester, String words) =>
      tester.tapOnText(find.textRange.ofSubstring(words));

  testWidgets('leads from a file that Claude names to its code', (tester) async {
    await show(tester, const Subtitle());
    await hear(tester, 'Bence asıl iş `round` dosyasında.');
    await click(tester, 'round');
    await settleUntil(tester, () => app.companionTalk.asked.length == 2);
    expect((room().room, app.openPath), (Room.code, 'libs/common/src/money/round.ts'));
    expect(app.companionTalk.asked.last, contains('The person picked this file'));
  });

  testWidgets('leads from a folder that Claude names to its map', (tester) async {
    await show(tester, const Subtitle());
    await hear(tester, 'Önce `libs/common/src/money` klasörüne bakalım mı?');
    await click(tester, 'libs/common/src/money');
    await settleUntil(tester, () => app.companionTalk.asked.length == 2);
    expect((room().room, room().folder), (Room.map, 'libs/common/src/money'));
    expect(app.companionTalk.asked.last, contains('The person opened this folder'));
  });

  testWidgets('has Claude lead to any other name', (tester) async {
    await show(tester, const Subtitle());
    await hear(tester, 'Yuvarlama `roundHalfUp` içinde.');
    await click(tester, 'roundHalfUp');
    await settleUntil(tester, () => app.companionTalk.asked.length == 2);
    expect(
      app.companionTalk.asked.last,
      contains('The person clicked on "roundHalfUp" in your words.'),
    );
    expect(app.container.read(companionProvider).lines.last.text, 'roundHalfUp');
  });

  testWidgets('takes a plain name for code when the words are about lines', (tester) async {
    await show(tester, const Subtitle());
    await hearAbout(tester, {1: 'Burada `money` açılıyor.'});
    await click(tester, 'money');
    await settleUntil(tester, () => app.companionTalk.asked.length == 2);
    expect(room().room, Room.code);
    expect(app.companionTalk.asked.last, contains('The person clicked on "money" in your words.'));
  });

  testWidgets('brings the light back to the lines that earlier words were about', (tester) async {
    await show(tester, const Subtitle());
    await hearAbout(tester, {1: 'Burada açılıyor.', 2: 'Burada kapanıyor.'});
    expect(light(), const LineRange.single(2));
    await click(tester, 'Burada açılıyor.');
    await settleUntil(tester, () => light() == const LineRange.single(1));
    expect(app.companionTalk.asked, hasLength(1));
  });

  testWidgets('keeps the rest of the answer when the person clicks on earlier words', (
    tester,
  ) async {
    await show(tester, const Subtitle(), readingPace: 1000);
    await tester.runAsync(() async {
      await app.use('open_file', {'path': _rate});
      await app.use('show', {'start_line': 1, 'end_line': 1, 'say': 'Burada açılıyor.'});
      await app.use('show', {'start_line': 2, 'end_line': 2, 'say': 'Burada kapanıyor.'});
    });
    await settleUntil(tester, () => light() == const LineRange.single(1));
    await tester.pump(const Duration(milliseconds: 300));
    await click(tester, 'Burada açılıyor.');
    app.companionTalk
      ..say('Sence?')
      ..endTurn();
    await settleUntil(tester, () => !app.container.read(companionProvider).isThinking);
    expect(app.companionTalk.interruptions, 0);
    await tester.tap(find.text('Sonraki adım'));
    await settleUntil(tester, () => app.performed.length == 3);
    expect(app.performed, ['Burada açılıyor.', 'Burada kapanıyor.', 'Sence?']);
  });

  testWidgets('moves on to the next lines when the person is done reading', (tester) async {
    await show(tester, const Column(children: [Subtitle(), AskLine()]), readingPace: 1000);
    await tester.runAsync(() async {
      await app.use('open_file', {'path': _rate});
      for (final line in [1, 2, 1]) {
        await app.use('show', {'start_line': line, 'end_line': line, 'say': 'Satır $line.'});
      }
    });
    await settleUntil(tester, () => light() == const LineRange.single(1));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('Sonraki adım'));
    await settleUntil(tester, () => light() == const LineRange.single(2));

    await tester.tap(find.byType(TextField));
    await tester.pump();
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await settleUntil(tester, () => light() == const LineRange.single(1));
    expect(find.text('Sonraki adım'), findsNothing);
    expect(app.companionTalk.asked, hasLength(1));
  });

  testWidgets('gives new words their whole width at once', (tester) async {
    await show(tester, const Align(alignment: Alignment.topLeft, child: Subtitle()));
    await hear(tester, 'Kısa.');
    await tester.pumpAndSettle();
    await tester.runAsync(() => app.ask('devam'));
    app.companionTalk.say('Bu cümle ötekinden çok daha uzun, satırın sonuna kadar gidiyor.');
    await settleUntil(tester, () => app.performed.length == 2);
    double widthOf<Shown extends Widget>() => tester.getSize(find.byType(Shown)).width;
    expect(widthOf<RemarkText>(), lessThanOrEqualTo(widthOf<AnimatedSize>()));
    app.companionTalk.endTurn();
    await settleUntil(tester, () => !app.container.read(companionProvider).isThinking);
  });

  testWidgets('comes to rest while the pointer lies on a link', (tester) async {
    await show(tester, const Subtitle());
    await hear(tester, 'Bence asıl iş `round` dosyasında.');
    await tester.pumpAndSettle();
    final place = tester.getRect(find.byType(RemarkText));
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: place.bottomRight + const Offset(40, 40));
    final links = find.textRange.ofSubstring('round').evaluate().single;
    final paragraph = links.renderObject;
    final box = paragraph.getBoxesForSelection(
      TextSelection(baseOffset: links.textRange.start, extentOffset: links.textRange.end),
    );
    await mouse.moveTo(paragraph.localToGlobal(box.single.toRect().center));
    var frames = 0;
    for (; frames < 20 && (frames == 0 || tester.binding.hasScheduledFrame); frames++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(frames, lessThan(6));
    await tester.pumpWidget(const SizedBox());
    expect(tester.takeException(), isNull);
  });

  testWidgets('leads from the talk back to the lines it was about', (tester) async {
    await show(tester, const TalkPage());
    await hearAbout(tester, {1: 'Burada açılıyor.', 2: 'Burada kapanıyor.'});
    await tester.tap(find.text('$_rate:1'));
    await settleUntil(tester, () => light() == const LineRange.single(1));
    expect((room().room, app.openPath), (Room.code, _rate));
  });

  testWidgets('leads from the place of a note to its lines', (tester) async {
    await show(tester, const NotePage());
    await tester.runAsync(
      () => app.desk.addNote(path: _rate, text: 'Kapanmıyor.', lines: const LineRange.single(2)),
    );
    await tester.pump();
    await tester.tap(find.text('$_rate:2'));
    await settleUntil(tester, () => light() == const LineRange.single(2));
    expect((room().room, app.openPath), (Room.code, _rate));
  });
}
