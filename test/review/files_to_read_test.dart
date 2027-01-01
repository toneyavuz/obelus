import 'package:flutter_test/flutter_test.dart';
import 'package:obelus/project/project-provider.dart';
import 'package:obelus_core/obelus_core.dart';

import '../support/app_fixture.dart';

void main() {
  test('keeps an approved file in sight, whatever becomes of it', () async {
    final app = await AppFixture.start();
    addTearDown(app.end);
    await app.project('shop', const {'a.ts': 'a\n', 'made.ts': '// @generated\n'});
    List<String> shown() => [
      for (final FileEntry(:path) in app.container.read(filesToReadProvider)) path,
    ];
    expect(shown(), ['a.ts']);
    await app.desk.approve([await app.desk.readFile('a.ts')]);
    await app.projects.write('shop', 'a.ts', '// @generated\nb\n');
    await app.desk.recheck();
    expect(shown(), ['a.ts']);
    expect(app.container.read(standingsProvider)['a.ts'], Standing.changed);
  });
}
