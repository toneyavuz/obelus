import 'package:flutter_test/flutter_test.dart';
import 'package:obelus/walk/walk.dart';

import '../support/app_fixture.dart';

const _root = '<page path="CLAUDE.md">\nMoney is kept in kuruş.\n</page>';
const _sale = '<page path="src/sale/AGENTS.md">\nNever round here.\n</page>';

void main() {
  late AppFixture app;

  setUp(() async {
    app = await AppFixture.start();
    await app.project('shop', {
      'CLAUDE.md': 'Money is kept in kuruş.\n',
      'src/main.ts': 'open();\n',
      'src/sale/AGENTS.md': 'Never round here.\n',
      'src/sale/round.ts': 'round();\n',
      'src/sale/rate.ts': 'rate();\n',
      'src/till/CLAUDE.md': '${'A till is a drawer. ' * 1000}\n',
      'src/till/till.ts': 'till();\n',
    });
  });

  tearDown(() => app.end());

  test('tells what the project has written about the part at hand, once', () async {
    await app.ask('ne yapıyor');
    expect(app.companionTalk.asked.single, contains(_root));
    expect(app.companionTalk.asked.single, isNot(contains('Never round here.')));

    final first = await app.use('open_file', {'path': 'src/sale/round.ts'});
    expect(first, contains(_sale));
    expect(first, isNot(contains(_root)));
    expect(first.indexOf(_sale), lessThan(first.indexOf('1 round();')));
    expect(await app.use('open_file', {'path': 'src/sale/rate.ts'}), isNot(contains('<page')));
  });

  test('tells it for a folder on the map too', () async {
    app.container.read(roomProvider.notifier).openFolder('src/sale');
    await app.ask('burası ne');
    expect(app.companionTalk.asked.single, contains(_root));
    expect(app.companionTalk.asked.single, contains(_sale));
  });

  test('gives the start of a long page and says where the rest is', () async {
    await app.ask('ne yapıyor');
    final answer = await app.use('open_file', {'path': 'src/till/till.ts'});
    expect(answer, contains('A till is a drawer.'));
    expect(answer, contains('Read src/till/CLAUDE.md for the rest.'));
    expect(answer.length, lessThan(13000));
  });
}
