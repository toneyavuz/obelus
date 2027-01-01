import 'dart:math';

const _symbolOrder = r'''_-,;:!?.'"()[]{}@*/\&#%`^+<=>|~$''';

const _baseLetters = {
  'a': 'áàâäãåāăą',
  'c': 'çćč',
  'd': 'ďđ',
  'e': 'éèêëēėęě',
  'g': 'ğģ',
  'i': 'ıíìîïīį',
  'l': 'łľļ',
  'n': 'ñńňņ',
  'o': 'öóòôõøōő',
  'r': 'řŕ',
  's': 'şśšș',
  't': 'ţťț',
  'u': 'üúùûūůűų',
  'y': 'ýÿ',
  'z': 'źżž',
};

final _baseOf = {
  for (final MapEntry(key: base, value: accented) in _baseLetters.entries)
    for (final unit in accented.codeUnits) unit: base.codeUnitAt(0),
};

const _digitRank = 100;
const _letterRank = 200;

int _rankOf(int unit) {
  if (_isDigit(unit)) return _digitRank;
  final symbol = _symbolOrder.indexOf(String.fromCharCode(unit));
  if (symbol != -1) return symbol + 1;
  if (unit <= 0x20) return 0;
  final lower = String.fromCharCode(unit).toLowerCase().codeUnitAt(0);
  return _letterRank + (_baseOf[lower] ?? lower);
}

bool _isDigit(int unit) => unit >= 0x30 && unit <= 0x39;

int _digitsEnd(String text, int start) {
  var end = start;
  while (end < text.length && _isDigit(text.codeUnitAt(end))) {
    end++;
  }
  return end;
}

int compareNaturally(String left, String right) {
  var a = 0;
  var b = 0;
  while (a < left.length && b < right.length) {
    final leftUnit = left.codeUnitAt(a);
    final rightUnit = right.codeUnitAt(b);
    if (_isDigit(leftUnit) && _isDigit(rightUnit)) {
      final leftEnd = _digitsEnd(left, a);
      final rightEnd = _digitsEnd(right, b);
      final byNumber = BigInt.parse(left.substring(a, leftEnd))
          .compareTo(BigInt.parse(right.substring(b, rightEnd)));
      if (byNumber != 0) return byNumber;
      a = leftEnd;
      b = rightEnd;
      continue;
    }
    final byRank = _rankOf(leftUnit).compareTo(_rankOf(rightUnit));
    if (byRank != 0) return byRank;
    a++;
    b++;
  }
  final byLength = (left.length - a).compareTo(right.length - b);
  return byLength != 0 ? byLength : _compareCase(left, right);
}

int _compareCase(String left, String right) {
  final byAccent = left.toLowerCase().compareTo(right.toLowerCase());
  if (byAccent != 0) return byAccent;
  for (var index = 0; index < min(left.length, right.length); index++) {
    final leftIsLower = left[index] == left[index].toLowerCase();
    final rightIsLower = right[index] == right[index].toLowerCase();
    if (leftIsLower != rightIsLower) return leftIsLower ? -1 : 1;
  }
  return 0;
}
