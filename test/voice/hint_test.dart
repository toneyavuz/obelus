import 'package:flutter_test/flutter_test.dart';
import 'package:obelus/voice/hint.dart';

const _lines = [
  "import { Encryptor } from './encryptor';",
  '',
  'export class SaleService {',
  '  async close(day: string) {',
  '    return this.database.transaction((tx) => tx.lock(day));',
  '  }',
  '}',
];

void main() {
  group('hintsOf', () {
    test('starts with Claude and goes on with the names nearest to the line', () {
      final hints = hintsOf(_lines, 5);
      expect(hints.first, 'Claude');
      expect(hints.indexOf('transaction'), lessThan(hints.indexOf('SaleService')));
      expect(hints.indexOf('SaleService'), lessThan(hints.indexOf('Encryptor')));
      expect(hints, contains('Service'));
    });

    test('leaves out short words and stays within a hundred', () {
      expect(hintsOf(_lines, 5), isNot(contains('day')));
      final many = List.generate(300, (index) => 'const value${index}name = 1;');
      expect(hintsOf(many, 150), hasLength(100));
    });
  });
}
