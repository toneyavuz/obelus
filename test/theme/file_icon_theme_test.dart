import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:obelus/theme/file-icon-theme.dart';

void main() {
  late FileIconTheme material;
  late FileIconTheme seti;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    material = await FileIconTheme.load(rootBundle, IconThemeChoice.material);
    seti = await FileIconTheme.load(rootBundle, IconThemeChoice.seti);
  });

  test('knows a file by its name, then by the longest ending', () {
    String? icon(String path) => material.nameOf(path, isDark: true);
    expect(icon('apps/shop/package.json'), 'nodejs');
    expect(icon('apps/shop/tsconfig.json'), 'tsconfig');
    expect(icon('src/sale.service.ts'), 'angular-service');
    expect(icon('src/sale.ts'), 'typescript');
    expect(icon('src/Dockerfile'), 'docker');
    expect(icon('src/letter.unknown'), 'file');
  });

  test('knows a folder by its last name', () {
    expect(material.nameOf('libs/common/src', isDark: true, isFolder: true), 'folder-src');
    expect(material.nameOf('apps/gems', isDark: true, isFolder: true), 'folder');
    expect(seti.nameOf('libs/common/src', isDark: true, isFolder: true), isNull);
  });

  test('has other icons for a light room', () {
    expect(seti.nameOf('a.ts', isDark: true), '_typescript');
    expect(seti.nameOf('a.ts', isDark: false), '_typescript_light');
    expect(material.nameOf('a.toml', isDark: false), 'toml_light');
    expect(material.nameOf('a.ts', isDark: false), 'typescript');
  });

  test('has a picture for every icon it names', () {
    for (final theme in [material, seti]) {
      for (final isDark in [true, false]) {
        for (final path in ['a.ts', 'a.dart', 'a.md', 'a.yaml', 'a.sql', 'README.md', 'x.none']) {
          expect(theme[theme.nameOf(path, isDark: isDark)!], isNotNull, reason: path);
        }
      }
    }
  });
}
