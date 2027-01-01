import 'package:flutter_test/flutter_test.dart';
import 'package:obelus/code/code-color.dart';
import 'package:obelus/theme/code-scope.dart';

List<(String, CodeScope)> read(String code, String? language) {
  final lines = code.split('\n');
  return [
    for (final (index, tokens) in colorize(code, language).indexed)
      for (final (:start, :end, :scope) in tokens) (lines[index].substring(start, end), scope),
  ];
}

void main() {
  test('tells apart what an editor colours apart', () {
    expect(
      read('''
@Controller('sale')
export class SaleService extends Base {
  async commit(dto: SaleDto) {
    const MAX_AGE = 14;
    if (this.db.rows === null) return find(dto.id, /x/); // done
  }
}''', 'typescript'),
      [
        ('@Controller', CodeScope.decorator),
        ("'sale'", CodeScope.string),
        ('export', CodeScope.control),
        ('class', CodeScope.keyword),
        ('SaleService', CodeScope.type),
        ('extends', CodeScope.keyword),
        ('Base', CodeScope.type),
        ('async', CodeScope.keyword),
        ('commit', CodeScope.function),
        ('dto', CodeScope.variable),
        ('SaleDto', CodeScope.type),
        ('const', CodeScope.keyword),
        ('MAX_AGE', CodeScope.constant),
        ('14', CodeScope.number),
        ('if', CodeScope.control),
        ('this', CodeScope.self),
        ('db', CodeScope.property),
        ('rows', CodeScope.property),
        ('null', CodeScope.literal),
        ('return', CodeScope.control),
        ('find', CodeScope.function),
        ('dto', CodeScope.variable),
        ('id', CodeScope.property),
        ('/x/', CodeScope.regexp),
        ('// done', CodeScope.comment),
      ],
    );
  });

  test('reads code inside a string as code', () {
    expect(read(r'`sold ${sale.total} g`', 'typescript'), [
      ('`sold ', CodeScope.string),
      ('sale', CodeScope.variable),
      ('total', CodeScope.property),
      (' g`', CodeScope.string),
    ]);
  });

  test('knows keys, tags and attributes', () {
    expect(read('{"name": true}', 'json'), [
      ('"name"', CodeScope.key),
      ('true', CodeScope.literal),
    ]);
    expect(read('<a href="x">', 'xml'), [
      ('a', CodeScope.tag),
      ('href', CodeScope.attribute),
      ('"x"', CodeScope.string),
    ]);
    expect(read('a { color: red }', 'css'), [('a', CodeScope.tag), ('color', CodeScope.key)]);
  });

  test('gives no colours to a language it does not know', () {
    expect(read('one two', languageOf('notes.txt')), isEmpty);
  });
}
