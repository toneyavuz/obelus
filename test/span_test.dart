import 'package:flutter_test/flutter_test.dart';
import 'package:obelus/text/span.dart';

void main() {
  test('finds code and strong words in a sentence', () {
    expect(readSpans('Burada `closeDay` **iki kez** çağrılıyor.'), [
      (style: SpanStyle.plain, text: 'Burada '),
      (style: SpanStyle.code, text: 'closeDay'),
      (style: SpanStyle.plain, text: ' '),
      (style: SpanStyle.strong, text: 'iki kez'),
      (style: SpanStyle.plain, text: ' çağrılıyor.'),
    ]);
  });

  test('leaves a single mark alone', () {
    expect(readSpans('2 * 3 ve `açık'), [(style: SpanStyle.plain, text: '2 * 3 ve `açık')]);
  });
}
