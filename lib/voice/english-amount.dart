import 'written-amount.dart';

const _groups = ['', 'thousand', 'million', 'billion', 'trillion'];
const _tens = [
  '',
  '',
  'twenty',
  'thirty',
  'forty',
  'fifty',
  'sixty',
  'seventy',
  'eighty',
  'ninety',
];
const _ones = [
  'zero',
  'one',
  'two',
  'three',
  'four',
  'five',
  'six',
  'seven',
  'eight',
  'nine',
  'ten',
  'eleven',
  'twelve',
  'thirteen',
  'fourteen',
  'fifteen',
  'sixteen',
  'seventeen',
  'eighteen',
  'nineteen',
];
const _months = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];
const _ordinals = {
  'one': 'first',
  'two': 'second',
  'three': 'third',
  'five': 'fifth',
  'eight': 'eighth',
  'nine': 'ninth',
  'twelve': 'twelfth',
};
const _currencies = {
  Currency.lira: ('lira', 'lira'),
  Currency.dollar: ('dollar', 'dollars'),
  Currency.euro: ('euro', 'euros'),
};
const _longestFraction = 3;

final _amounts = amountPattern(thousands: ',', ordinal: r'(?:st|nd|rd|th)(?!\p{L})');
final _lastWord = RegExp(r'[a-z]+$');

String speakEnglishAmounts(String text) => speakAmounts(text, _amounts, (
  amount: _speak,
  date: (day, month, year) =>
      '${_months[month - 1]} ${_toOrdinal(spellEnglish(day))}, ${spellEnglish(year)}',
  number: spellEnglish,
  point: 'point',
  signs: const {' + ': ' plus ', ' = ': ' equals ', ' × ': ' times ', ' − ': ' minus ', '→': ','},
));

String spellEnglish(int value) {
  if (value == 0) return _ones.first;
  final words = <String>[];
  for (var rest = value, group = 0; rest > 0; rest ~/= 1000, group++) {
    final part = rest % 1000;
    if (part == 0) continue;
    words.insertAll(0, [..._spellHundreds(part), if (group > 0) _groups[group]]);
  }
  return words.join(' ');
}

List<String> _spellHundreds(int value) {
  final hundreds = value ~/ 100;
  final rest = value % 100;
  return [
    if (hundreds > 0) ...[_ones[hundreds], 'hundred'],
    if (rest >= 20)
      rest % 10 == 0 ? _tens[rest ~/ 10] : '${_tens[rest ~/ 10]}-${_ones[rest % 10]}'
    else if (rest > 0)
      _ones[rest],
  ];
}

String _speak(WrittenAmount amount, String before) {
  final (
    :isNegative,
    :whole,
    :digits,
    :mark,
    :fraction,
    :isPercent,
    :currency,
    :isOrdinal,
    :ending,
  ) = amount;
  final number = whole == null ? _spellDigits(digits) : spellEnglish(whole);
  final unit = switch (_currencies[currency]) {
    (final one, final many) => whole == 1 && fraction == null ? one : many,
    null => null,
  };
  final hasCents = unit != null && fraction?.length == 2;
  final spoken = switch (fraction) {
    null => isOrdinal ? _toOrdinal(number) : number,
    '00' when hasCents => '$number $unit',
    final cents when hasCents => '$number $unit ${spellEnglish(int.parse(cents))}',
    final minutes when mark == ':' => '$number ${_spellMinutes(minutes)}',
    final rest => '$number point ${_spellFraction(rest)}',
  };
  return [
    if (isNegative) 'minus',
    if (ending.isEmpty) spoken else "$spoken'$ending",
    if (isPercent) 'percent',
    if (unit != null && !hasCents) unit,
  ].join(' ');
}

String _spellMinutes(String digits) => switch (int.parse(digits)) {
  0 => "o'clock",
  final minutes when minutes < 10 => 'oh ${spellEnglish(minutes)}',
  final minutes => spellEnglish(minutes),
};

String _spellFraction(String digits) => digits.length > _longestFraction
    ? '${_spellDigits(digits.substring(0, 2))} something'
    : _spellDigits(digits);

String _spellDigits(String digits) => digits.split('').map((d) => _ones[int.parse(d)]).join(' ');

String _toOrdinal(String number) => number.replaceFirstMapped(_lastWord, (match) {
  final word = match[0]!;
  return _ordinals[word] ??
      (word.endsWith('y') ? '${word.substring(0, word.length - 1)}ieth' : '${word}th');
});
