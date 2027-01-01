import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:obelus/language/language.dart';
import 'package:obelus/companion/companion-state.dart';
import 'package:obelus/companion/companion.dart';
import 'package:obelus/setting/setting-store.dart';
import 'package:obelus/voice/hearing.dart';
import 'package:obelus_core/obelus_core.dart';

import '../../packages/obelus_core/test/support/project_fixture.dart';
import '../support/app_fixture.dart';

const files = {'src/main.ts': 'open();\nclose();\n', 'src/sale.ts': 'one\ntwo\nthree\n'};

void main() {
  late AppFixture app;

  CompanionState talk() => app.container.read(companionProvider);

  setUp(() async {
    app = await AppFixture.start();
    await app.project('shop', files);
  });

  tearDown(() => app.end());

  test('introduces the project once, and then only what is new on the screen', () async {
    app.companion.begin();
    await app.untilAsked(1);
    expect(app.companionTalk.asked.single, contains('<project name="shop">'));
    expect(app.companionTalk.asked.single, contains('src: 2 files, 0 changed, 0 reviewed'));

    await app.use('open_file', {'path': 'src/sale.ts'});
    await until(() => app.openPath == 'src/sale.ts');
    app.companionTalk
      ..say('Merhaba.')
      ..endTurn();
    await until(() => !talk().isThinking);

    await app.ask('bu ne');
    expect(app.companionTalk.asked.last, isNot(contains('<project')));
    expect(app.companionTalk.asked.last, contains('file: src/sale.ts, 3 lines'));
    expect(
      app.companionTalk.asked.last,
      isNot(contains('2 two')),
      reason: 'open_file already told it',
    );
    expect(app.companionTalk.asked.last, endsWith('<reviewer>bu ne</reviewer>'));
  });

  test('reminds Claude of the earlier days', () async {
    await app.desk.putStory(
      const Story(
        title: 'Gün sonu',
        example: 'Ayşe',
        stops: [Stop(path: 'src/main.ts', title: 'Başlar')],
      ),
    );
    await app.desk.visit('src/sale.ts', 'an older version');
    await app.desk.approve([await app.desk.readFile('src/main.ts')]);
    await app.projects.write('shop', 'src/main.ts', 'open(1);\n');
    await app.desk.recheck();
    await app.desk.addNote(path: 'src/sale.ts', text: 'Kuruş kaybı.');
    await app.desk.keepTalk(const [
      TalkLine(text: 'devam', isReviewer: true),
      TalkLine(text: 'Sırada kasa var, geçelim mi?', isReviewer: false),
    ]);
    await app.ask('nerede kalmıştık');
    expect(
      app.companionTalk.asked.single,
      contains(
        'How your last talk ended, earlier today:\n'
        'the person: devam\n'
        'you: Sırada kasa var, geçelim mi?',
      ),
    );
    expect(app.companionTalk.asked.single, contains('the newest at the end:\nsrc/sale.ts'));
    expect(app.companionTalk.asked.single, contains('"Gün sonu", Başlar'));
    expect(
      app.companionTalk.asked.single,
      contains('changed after their approval: 1, deleted after it: 0.\nsrc/main.ts\n'),
    );
    expect(app.companionTalk.asked.single, contains('src/sale.ts: Kuruş kaybı.'));
  });

  test('passes on what else the words may have been', () async {
    app.companion.say('tıp yanlış', alsoHeard: ['tıp yanlış', 'tip yanlış']);
    await app.untilAsked(1);
    expect(app.companionTalk.asked.single, contains('<also_heard_as>tip yanlış</also_heard_as>'));
  });

  test('gives the answer sentence by sentence and keeps the talk', () async {
    app.voice.isInstant = true;
    await app.ask('nerede kapanıyor');
    app.companionTalk.say('Burada kapanıyor. Ama hiçbir şey yazmıyor');
    await until(() => app.performed.length == 2);
    expect(app.performed, ['Burada kapanıyor.', 'Ama hiçbir şey yazmıyor']);
    expect(talk().isThinking, isTrue);
    app.companionTalk.endTurn();
    await until(() => !talk().isThinking);
    expect(talk().lines.map((line) => (line.isReviewer, line.text.trim())), [
      (true, 'nerede kapanıyor'),
      (false, 'Burada kapanıyor. Ama hiçbir şey yazmıyor'),
    ]);
  });

  test('keeps beside the words the lines they are about', () async {
    app.voice.isInstant = true;
    await app.use('open_file', {'path': 'src/sale.ts'});
    await app.ask('ne yapıyor');
    app.companionTalk.say('Bakıyorum. Buldum.');
    await until(() => app.performed.length == 2);
    await app.use('open_file', {'path': 'src/sale.ts'});
    await app.use('show', {'start_line': 1, 'end_line': 2, 'say': 'Burada ekliyor.'});
    await app.use('show', {'start_line': 1, 'end_line': 2, 'say': 'İki kere.'});
    app.companionTalk
      ..say('Sence?')
      ..endTurn();
    await until(() => app.desk.lastTalk?.lines.length == 4);
    const place = (path: 'src/sale.ts', lines: LineRange(1, 2));
    expect(talk().lines.map((line) => (line.text, line.place)), [
      ('ne yapıyor', null),
      ('Bakıyorum. Buldum.', null),
      ('Burada ekliyor. İki kere.', place),
      ('Sence?', null),
    ]);
    expect(app.desk.lastTalk!.lines[2].place, place);
  });

  test('keeps the last lines of the talk with the project', () async {
    app.voice.isInstant = true;
    await app.ask('ne yapıyor');
    app.companionTalk
      ..say('Açıyor. Sonra kapatıyor.')
      ..endTurn();
    await until(() => app.desk.lastTalk != null);
    expect(
      [for (final line in app.desk.lastTalk!.lines) line.text],
      ['ne yapıyor', 'Açıyor. Sonra kapatıyor.'],
    );
  });

  test('goes on with the talk when the person chooses another model', () async {
    await app.ask('ne yapıyor');
    app.companionTalk
      ..say('Açıyor.')
      ..endTurn();
    await until(() => !talk().isThinking);
    app.container
        .read(settingsProvider.notifier)
        .change((settings) => settings.copyWith(models: {Assistant.claude: 'claude-deep'}));
    await app.ask('neden');
    expect(app.conversations, hasLength(1));
    expect(app.companionTalk.models, ['claude-deep']);
    expect([for (final line in talk().lines) line.text], ['ne yapıyor', 'Açıyor.', 'neden']);
  });

  test('hands the talk over when the person chooses another assistant', () async {
    app.programs = const {Assistant.claude: '/bin/claude', Assistant.codex: '/bin/codex'};
    await app.ask('ne yapıyor');
    final before = app.companionTalk..say('Açıyor.');
    await until(() => app.performed.isNotEmpty);
    app.container
        .read(settingsProvider.notifier)
        .change((settings) => settings.copyWith(assistant: Assistant.codex));
    expect(before.isClosed, isTrue);
    expect(talk().isThinking, isFalse);

    app.companion.say('neden');
    await until(() => app.conversations.length == 2 && app.companionTalk.asked.isNotEmpty);
    expect(app.companionTalk.asked.single, contains('<project name="shop">'));
    expect(app.companionTalk.asked.single, contains('Açıyor.'), reason: 'it knows the talk so far');
    expect(app.started.last.assistant, Assistant.codex);
    expect(app.started.last.setup.program, '/bin/codex');
    expect(app.started.last.setup.model, 'codex-quick');
    expect([for (final line in talk().lines) line.text], ['ne yapıyor', 'Açıyor.', 'neden']);
  });

  test('talks with the one that is installed until the person chooses', () async {
    app.programs = const {Assistant.gemini: '/bin/agy'};
    await app.ask('ne yapıyor');
    expect(app.started.single.assistant, Assistant.gemini);
  });

  test('says that the chosen one is not installed, and finds it once it is', () async {
    app.container
        .read(settingsProvider.notifier)
        .change((settings) => settings.copyWith(assistant: Assistant.codex));
    app.companion.say('ne yapıyor');
    await until(() => talk().problem == CompanionProblem.notInstalled);
    app.programs = const {Assistant.codex: '/bin/codex'};
    app.companion.say('ne yapıyor');
    await until(() => app.conversations.isNotEmpty && app.companionTalk.asked.isNotEmpty);
    expect(talk().problem, isNull);
  });

  test('goes on in the language that the person changes to', () async {
    await app.ask('ne yapıyor');
    expect(app.companionTalk.asked.single, isNot(contains('Speak')));
    app.companionTalk
      ..say('Açıyor.')
      ..endTurn();
    await until(() => !talk().isThinking);
    app.container
        .read(settingsProvider.notifier)
        .change((settings) => settings.copyWith(language: Language.english));
    await app.ask('why');
    expect(app.conversations, hasLength(1));
    expect(app.companionTalk.asked.last, contains('Speak English from now on.'));
    expect(talk().lines, hasLength(3));
    app.companionTalk.endTurn();
    await until(() => !talk().isThinking);
    await app.ask('go on');
    expect(app.companionTalk.asked.last, isNot(contains('Speak English')));
  });

  test('keeps only what was really said, and tells Claude where it was cut off', () async {
    await app.container.read(hearingProvider.notifier).start('tr-TR');
    await app.ask('anlat');
    app.companionTalk.say('Bu duyuldu. Bu duyulmadı.');
    await until(() => app.voice.spoken.length == 1);
    app.companion.say('dur');
    app.companionTalk.endTurn();
    await app.untilAsked(2);
    expect(app.companionTalk.asked.last, contains('cut you off while you said "Bu duyuldu."'));
    expect(talk().lines.map((line) => line.text), ['anlat', 'Bu duyuldu.', 'dur']);
  });

  test('falls silent when the person speaks again, and answers the new question', () async {
    await app.ask('anlat');
    app.companion.say('dur, şunu sor');
    expect(app.companionTalk.interruptions, 1);
    app.companionTalk.say('Eski cevap.');
    await app.use('show', {'start_line': 1, 'end_line': 1, 'say': 'Eski ışık.'});
    app.companionTalk.endTurn();
    await app.untilAsked(2);
    app.companionTalk.say('Yeni cevap.');
    await until(() => app.performed.isNotEmpty);
    expect(app.performed, ['Yeni cevap.']);
  });

  test('loses no words when the person goes on before Claude could be asked', () async {
    await app.ask('bu ne');
    app.companion
      ..say('Bence bu yanlış.')
      ..say('Çünkü kuruşları atıyor.');
    app.companionTalk.endTurn();
    await app.untilAsked(2);
    expect(
      app.companionTalk.asked.last,
      endsWith(
        '<reviewer>Bence bu yanlış.</reviewer>\n<reviewer>Çünkü kuruşları atıyor.</reviewer>',
      ),
    );
  });

  test('loses no words that were said while Claude was still starting', () async {
    app.companion
      ..say('Bence bu yanlış.')
      ..say('Çünkü kuruşları atıyor.');
    await app.untilAsked(1);
    expect(app.companionTalk.asked.single, contains('<reviewer>Bence bu yanlış.</reviewer>'));
    expect(
      app.companionTalk.asked.single,
      contains('<reviewer>Çünkü kuruşları atıyor.</reviewer>'),
    );
  });

  test('forgets the waiting words when the person silences Claude', () async {
    await app.ask('bu ne');
    app.companion
      ..say('Bence bu yanlış.')
      ..interrupt()
      ..say('Neyse, devam et.');
    app.companionTalk.endTurn();
    await app.untilAsked(2);
    expect(app.companionTalk.asked.last, isNot(contains('Bence bu yanlış.')));
  });

  test('says that Claude is not signed in, and tries again with the next question', () async {
    await app.ask('merhaba');
    app.companionTalk.endTurn(problem: 'Not logged in · Please run /login');
    await until(() => talk().problem == CompanionProblem.notSignedIn);
    app.companion.say('merhaba');
    await until(() => app.conversations.length == 2 && app.companionTalk.asked.isNotEmpty);
    expect(talk().problem, isNull);
  });

  test('does not start Claude when the talk would be paid for by use', () async {
    app.login = const PaidLogin();
    app.companion.say('merhaba');
    await until(() => talk().problem == CompanionProblem.paidLogin);
    expect(app.conversations, isEmpty);

    app.login = const PlanLogin('team');
    await app.ask('merhaba');
    expect(talk().problem, isNull);
  });

  test('stops when the plan is used up, and asks nothing before it is renewed', () async {
    final renewal = DateTime.now().add(const Duration(hours: 1));
    await app.ask('anlat');
    app.companionTalk.reachLimit(renewal);
    await until(() => talk().problem == CompanionProblem.limitReached);
    expect((app.companionTalk.isClosed, talk().until), (true, renewal));

    app.companion.say('devam');
    await pumpEventQueue();
    expect(app.conversations, hasLength(1));
    expect((talk().problem, talk().until), (CompanionProblem.limitReached, renewal));
  });

  test('asks nothing when the plan was used up elsewhere in the meantime', () async {
    final renewal = DateTime.now().add(const Duration(hours: 1));
    await app.ask('anlat');
    app.companionTalk
      ..say('Bu bir mağaza.')
      ..endTurn()
      ..limit = Future.value(LimitReached(renewal));
    await until(() => !talk().isThinking);

    app.companion.say('devam');
    await until(() => talk().problem == CompanionProblem.limitReached);
    expect(app.companionTalk.asked, hasLength(1));
    expect((app.companionTalk.isClosed, talk().until), (true, renewal));
  });

  test('keeps a new question when Claude leaves while the plan is being checked', () async {
    await app.ask('anlat');
    app.companionTalk.endTurn();
    await until(() => !talk().isThinking);
    final check = Completer<LimitReached?>();
    final left = app.companionTalk..limit = check.future;
    app.companion.say('devam');
    await pumpEventQueue();
    left.leave('gone');
    await until(() => talk().problem == CompanionProblem.stopped);

    app.companion.say('yeniden');
    check.complete(null);
    await until(() => app.conversations.length == 2 && app.companionTalk.asked.isNotEmpty);
    expect(left.asked, hasLength(1));
    expect(app.companionTalk.asked.single, contains('yeniden'));
  });

  test('asks nothing while it cannot tell what is left of the plan', () async {
    await app.ask('anlat');
    app.companionTalk
      ..endTurn()
      ..limit = (Future<LimitReached?>.error(const FormatException('unreadable'))..ignore());
    await until(() => !talk().isThinking);
    app.companion.say('devam');
    await until(() => talk().problem == CompanionProblem.stopped);
    expect(app.companionTalk.asked, hasLength(1));
    expect(app.companionTalk.isClosed, isTrue);
  });

  test('talks again once the plan is renewed', () async {
    await app.ask('anlat');
    app.companionTalk.reachLimit(DateTime.now().subtract(const Duration(minutes: 1)));
    await until(() => talk().problem == CompanionProblem.limitReached);
    app.companion.say('devam');
    await until(() => app.conversations.length == 2 && app.companionTalk.asked.isNotEmpty);
    expect(talk().problem, isNull);
  });

  test('notices that the program of Claude has ended', () async {
    await app.ask('merhaba');
    app.companionTalk.leave('killed');
    await until(() => talk().problem == CompanionProblem.stopped);
    expect(talk().message, 'killed');
    expect(talk().isThinking, isFalse);
  });
}
