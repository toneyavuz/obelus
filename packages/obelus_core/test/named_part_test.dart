import 'package:obelus_core/obelus_core.dart';
import 'package:test/test.dart';

const paths = [
  'README.md',
  'apps/user/src/index.ts',
  'apps/user/src/module/sale/sale.service.ts',
  'apps/user/src/module/sale/sale.service.spec.ts',
  'apps/user/src/module/sale/dto/index.ts',
  'apps/website/src/index.ts',
  'apps/website/src/module/site/shop-site.service.ts',
  'apps/website/src/module/site/dto/index.ts',
  'libs/common/src/money/money.ts',
];

void main() {
  NamedPart? named(String name, {String near = ''}) => partNamed(name, paths, near: near);

  test('finds a file by its path, its name, or its name without the ending', () {
    const service = (path: 'apps/website/src/module/site/shop-site.service.ts', isFile: true);
    expect(named(service.path), service);
    expect(named('shop-site.service.ts'), service);
    expect(named('shop-site.service'), service);
    expect(named('site/shop-site.service'), service);
    expect(named('./README.md'), (path: 'README.md', isFile: true));
  });

  test('finds a folder by its path or by its last names', () {
    const site = (path: 'apps/website/src/module/site', isFile: false);
    expect(named('apps/website/src/module/site/'), site);
    expect(named('module/site'), site);
    expect(named('site'), site);
  });

  test('takes the folder when a file in it has the same name', () {
    expect(named('money'), (path: 'libs/common/src/money', isFile: false));
  });

  test('takes the one that is nearest to what the talk is about', () {
    expect(named('index.ts', near: 'apps/website/src/module/site/shop-site.service.ts'), (
      path: 'apps/website/src/module/site/dto/index.ts',
      isFile: true,
    ));
    expect(named('dto', near: 'apps/user'), (path: 'apps/user/src/module/sale/dto', isFile: false));
  });

  test('leads nowhere when nothing or more than one thing has the name', () {
    expect(named('SaleService'), isNull);
    expect(named('dto'), isNull);
    expect(named('/'), isNull);
  });
}
