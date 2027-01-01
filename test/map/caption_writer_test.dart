import 'package:flutter_test/flutter_test.dart';
import 'package:obelus/map/caption-writer.dart';
import 'package:obelus/project/project-provider.dart';
import 'package:obelus/walk/walk.dart';

import '../../packages/obelus_core/test/support/project_fixture.dart';
import '../support/app_fixture.dart';

void main() {
  late AppFixture app;

  setUp(() async {
    app = await AppFixture.start();
    await app.project('shop', {
      'README.md': '# Shop\nSells coffee.\n',
      'src/sale/README.md': 'Takes an order from cart to receipt.\n',
      'src/sale/sale.service.ts': 'import { Money } from "./money";\n\nexport class Sale {\n}\n',
      'src/sale/sale.service.spec.ts': 'it("sells");\n',
      'src/stock/count.ts': 'count();\n',
      'src/main.ts': 'open();\n',
    });
  });

  tearDown(() => app.end());

  Map<String, String> captions() => app.container.read(captionsProvider);

  void openFolder(String folder) => app.container.read(roomProvider.notifier).openFolder(folder);

  void openMap(String folder) {
    openFolder(folder);
    app.container.listen(mapCaptionsProvider, (_, _) {});
  }

  test('asks nothing for a map that is drawn as a wave', () async {
    await app.project('large', {
      for (var index = 0; index < 60; index++) ...{
        'a/$index.ts': 'a();\n',
        'b/$index.ts': 'b();\n',
      },
    });
    app.container.listen(mapCaptionsProvider, (_, _) {});
    await pumpEventQueue();
    expect(app.captionQuestions, isEmpty);
  });

  test('asks once for what has no line yet and keeps what comes back', () async {
    app.captionAnswer = 'src\tSatış ve fiş.\nsrc/main.ts\tBaşlangıç\nnowhere\tYok\n';
    openMap('src');
    await until(() => captions().length == 2);
    expect(captions(), {'src': 'Satış ve fiş', 'src/main.ts': 'Başlangıç'});
    expect(app.captionQuestions.single, contains('Sells coffee.'));
    expect(app.captionQuestions.single, contains('folder src, 5 files: sale, stock, main.ts'));

    app.container.read(roomProvider.notifier).showFolder([]);
    await until(() => app.captionQuestions.length == 2);
    openFolder('src');
    await pumpEventQueue();
    expect(app.captionQuestions, hasLength(2));
  });

  test('gives a glimpse of folders and files, without imports', () async {
    openMap('src');
    await until(() => app.captionQuestions.length == 1);
    expect(app.captionQuestions.last, contains('Takes an order from cart to receipt.'));

    openFolder('src/sale');
    await until(() => app.captionQuestions.length == 2);
    final question = app.captionQuestions.last;
    expect(question, contains('file src/sale/sale.service.ts\n  export class Sale {'));
    expect(question, isNot(contains('import')));
  });

  test('takes the rules of the person along', () async {
    await app.desk.remember('Say mağaza, never dükkân.');
    openMap('src');
    await until(() => app.captionQuestions.isNotEmpty);
    expect(app.captionQuestions.single, contains('Say mağaza, never dükkân.'));
  });

  test('reads only lines for paths that were asked for', () {
    expect(
      captionsIn(
        'Here are the lines:\nsrc/sale\tSatış ve iade.\n`src`\tKod\nsrc/main.ts   Başlangıç\n'
        'src/long\t${'çok uzun ' * 12}',
        {'src/sale', 'src', 'src/main.ts', 'src/long'},
      ),
      {'src/sale': 'Satış ve iade', 'src/main.ts': 'Başlangıç'},
    );
  });
}
