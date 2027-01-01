import 'package:obelus_core/obelus_core.dart';
import 'package:test/test.dart';

void main() {
  group('replaceLines', () {
    const text = 'one\ntwo\nthree\n';

    test('swaps lines and leaves the rest as it was', () {
      expect(replaceLines(text, const LineRange(2, 2), ['2', '2b']), 'one\n2\n2b\nthree\n');
    });

    test('removes lines when there is nothing to put in their place', () {
      expect(replaceLines(text, const LineRange(1, 2), []), 'three\n');
      expect(replaceLines(text, const LineRange(2, 2), ['']), 'one\n\nthree\n');
    });

    test('keeps the line endings the file uses', () {
      expect(replaceLines('a\r\nb\r\n', const LineRange(2, 2), ['B', 'C']), 'a\r\nB\r\nC\r\n');
    });

    test('does not add a newline to a file that ends without one', () {
      expect(replaceLines('a\nb', const LineRange(2, 2), ['B']), 'a\nB');
    });
  });
}
