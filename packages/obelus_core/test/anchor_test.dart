import 'package:obelus_core/obelus_core.dart';
import 'package:test/test.dart';

final source = splitLines('''
async function login(dto) {
  const user = await find(dto);
  if (!user) {
    throw new NotFound();
  }
  if (user.isBlocked) {
    throw new Forbidden();
  }
  return sign(user);
}''');

void expectPlacement(AnchorPlacement placement, LineRange range, AnchorState state) {
  expect(placement.range, range);
  expect(placement.state, state);
}

void main() {
  group('placeAnchor', () {
    test('stays on its lines while the file is unchanged', () {
      final anchor = createAnchor(source, const LineRange(3, 5));
      expectPlacement(placeAnchor(anchor, source), const LineRange(3, 5), AnchorState.inPlace);
    });

    test('follows its lines when code is added above', () {
      final anchor = createAnchor(source, const LineRange(9, 9));
      final edited = ['// first', '// second', ...source];
      expectPlacement(placeAnchor(anchor, edited), const LineRange(11, 11), AnchorState.moved);
    });

    test('tells two identical lines apart by what surrounds them', () {
      final anchor = createAnchor(source, const LineRange(8, 8));
      final edited = [
        ...source.sublist(0, 2),
        '  audit();',
        '  trace();',
        '  log();',
        ...source.sublist(2),
      ];
      expect(edited[7], edited[10]);
      expect(placeAnchor(anchor, edited).range, const LineRange(11, 11));
    });

    test('keeps its place and says so when the commented line itself is rewritten', () {
      final anchor = createAnchor(source, const LineRange(4, 4));
      final edited = ['// note', ...source];
      edited[4] = '    throw new Unauthorized();';
      expectPlacement(placeAnchor(anchor, edited), const LineRange(5, 5), AnchorState.changed);
    });

    test('never points past the end of a file that became shorter', () {
      final anchor = createAnchor(source, const LineRange(9, 10));
      expectPlacement(
        placeAnchor(anchor, ['only line']),
        const LineRange(1, 1),
        AnchorState.changed,
      );
    });

    test('keeps the whole range of a long selection while quoting only its beginning', () {
      final long = List.generate(500, (index) => 'line ${index + 1}');
      final anchor = createAnchor(long, const LineRange(10, 400));
      expect(anchor.quote.split('\n'), hasLength(200));
      expect(placeAnchor(anchor, long).range, const LineRange(10, 400));
    });
  });
}
