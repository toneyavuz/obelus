import 'package:obelus_core/obelus_core.dart';
import 'package:test/test.dart';

void main() {
  group('areaOf', () {
    for (final (path, area) in [
      ('apps/auth/src/auth.module.ts', 'apps/auth'),
      ('db/schema/auth.ts', 'db/schema'),
      ('db/seed.ts', 'db'),
      ('lib/core/api/client.dart', 'lib'),
      ('internal/store/book.go', 'internal'),
      ('package.json', rootArea),
    ]) {
      test('puts $path under "$area"', () {
        expect(areaOf(path), area);
      });
    }
  });

  group('sortForReading', () {
    test('reads shared code first, then the program, its tools and tests, and the root files '
        'last', () {
      expect(
        sortForReading([
          'package.json',
          '.github/workflows/ci.yml',
          'test/helper.ts',
          'docs/setup.md',
          'scripts/release.sh',
          'db/migrations/0001_init.sql',
          'mystery/index.ts',
          'apps/user/src/main.ts',
          'libs/common/src/index.ts',
        ]),
        [
          'libs/common/src/index.ts',
          'apps/user/src/main.ts',
          'mystery/index.ts',
          'db/migrations/0001_init.sql',
          'scripts/release.sh',
          'test/helper.ts',
          'docs/setup.md',
          '.github/workflows/ci.yml',
          'package.json',
        ],
      );
    });

    test('puts letters with accents next to the plain ones', () {
      expect(sortForReading(['src/zeta.dart', 'src/çark.dart', 'src/ürün.dart', 'src/dal.dart']), [
        'src/çark.dart',
        'src/dal.dart',
        'src/ürün.dart',
        'src/zeta.dart',
      ]);
    });

    test('opens a folder with its notes, module, controller and service, each followed by its '
        'test', () {
      const folder = 'apps/user/src/module/sale';
      expect(
        sortForReading([
          '$folder/dto/sale.dto.ts',
          '$folder/trade-in-stock.pglite-spec.ts',
          '$folder/sale.service.pglite-spec.ts',
          '$folder/sale.service.ts',
          '$folder/special-matrah.ts',
          '$folder/sale.controller.spec.ts',
          '$folder/sale.controller.ts',
          '$folder/sale.module.ts',
          '$folder/CLAUDE.md',
          '$folder/special-matrah.spec.ts',
        ]),
        [
          '$folder/CLAUDE.md',
          '$folder/sale.module.ts',
          '$folder/sale.controller.ts',
          '$folder/sale.controller.spec.ts',
          '$folder/sale.service.ts',
          '$folder/sale.service.pglite-spec.ts',
          '$folder/special-matrah.ts',
          '$folder/special-matrah.spec.ts',
          '$folder/trade-in-stock.pglite-spec.ts',
          '$folder/dto/sale.dto.ts',
        ],
      );
    });

    for (final (source, tested, other) in [
      ('internal/store/book.go', 'internal/store/book_test.go', 'internal/store/zone.go'),
      ('worker/curve.py', 'worker/test_curve.py', 'worker/zone.py'),
      ('Sources/Editor.swift', 'Sources/EditorTests.swift', 'Sources/Zone.swift'),
    ]) {
      test('puts the test right after $source', () {
        expect(sortForReading([other, tested, source]), [source, tested, other]);
      });
    }

    test('keeps every folder in one piece', () {
      expect(
        sortForReading([
          'apps/auth/src/2fa/totp.ts',
          'apps/auth/src/auth.module.ts',
          'apps/auth/src/2fa/dto/challenge.dto.ts',
          'apps/auth/src/display/display.module.ts',
          'apps/auth/src/2fa/two-factor.module.ts',
        ]),
        [
          'apps/auth/src/auth.module.ts',
          'apps/auth/src/2fa/two-factor.module.ts',
          'apps/auth/src/2fa/totp.ts',
          'apps/auth/src/2fa/dto/challenge.dto.ts',
          'apps/auth/src/display/display.module.ts',
        ],
      );
    });

    test('orders numbered migrations by number', () {
      expect(sortForReading(['db/migrations/0010_b.sql', 'db/migrations/0009_a.sql']), [
        'db/migrations/0009_a.sql',
        'db/migrations/0010_b.sql',
      ]);
    });
  });
}
