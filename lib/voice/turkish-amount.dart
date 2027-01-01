import 'written-amount.dart';

const _groups = ['', 'bin', 'milyon', 'milyar', 'trilyon'];
const _tens = ['', 'on', 'yirmi', 'otuz', 'kırk', 'elli', 'altmış', 'yetmiş', 'seksen', 'doksan'];
const _ones = ['sıfır', 'bir', 'iki', 'üç', 'dört', 'beş', 'altı', 'yedi', 'sekiz', 'dokuz'];
const _months = [
  'ocak',
  'şubat',
  'mart',
  'nisan',
  'mayıs',
  'haziran',
  'temmuz',
  'ağustos',
  'eylül',
  'ekim',
  'kasım',
  'aralık',
];
const _currencies = {Currency.lira: 'lira', Currency.dollar: 'dolar', Currency.euro: 'avro'};
const _ordinals = {
  'bir': 'birinci',
  'iki': 'ikinci',
  'üç': 'üçüncü',
  'dört': 'dördüncü',
  'beş': 'beşinci',
  'altı': 'altıncı',
  'yedi': 'yedinci',
  'sekiz': 'sekizinci',
  'dokuz': 'dokuzuncu',
  'on': 'onuncu',
  'yirmi': 'yirminci',
  'otuz': 'otuzuncu',
  'kırk': 'kırkıncı',
  'elli': 'ellinci',
  'altmış': 'altmışıncı',
  'yetmiş': 'yetmişinci',
  'seksen': 'sekseninci',
  'doksan': 'doksanıncı',
  'yüz': 'yüzüncü',
  'bin': 'bininci',
  'milyon': 'milyonuncu',
  'milyar': 'milyarıncı',
};
const _afterBackVowel = {'e': 'a', 'i': 'ı', 'ü': 'u', 'ö': 'o'};
const _longestFraction = 3;

final _amounts = amountPattern(thousands: '.', ordinal: r'\.(?=\s+\p{Ll})');
final _isClock = RegExp(r'\bsaat(?:i|in)?\s+$', caseSensitive: false);

String speakTurkishAmounts(String text) => speakAmounts(text, _amounts, (
  amount: _speak,
  date: (day, month, year) => '${spellTurkish(day)} ${_months[month - 1]} ${spellTurkish(year)}',
  number: spellTurkish,
  point: 'nokta',
  signs: const {' + ': ' artı ', ' = ': ' eşittir ', ' × ': ' çarpı ', ' − ': ' eksi ', '→': ','},
));

String spellTurkish(int value) {
  if (value == 0) return _ones.first;
  final words = <String>[];
  for (var rest = value, group = 0; rest > 0; rest ~/= 1000, group++) {
    final part = rest % 1000;
    if (part == 0) continue;
    words.insertAll(0, [
      if (group != 1 || part != 1) ..._spellHundreds(part),
      if (group > 0) _groups[group],
    ]);
  }
  return words.join(' ');
}

List<String> _spellHundreds(int value) {
  final hundreds = value ~/ 100;
  return [
    if (hundreds > 1) _ones[hundreds],
    if (hundreds > 0) 'yüz',
    if (value % 100 >= 10) _tens[value % 100 ~/ 10],
    if (value % 10 > 0) _ones[value % 10],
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
  final unit = _currencies[currency];
  final number = whole == null ? _spellDigits(digits) : spellTurkish(whole);
  final isClock = mark == ':' || (mark == '.' && _isClock.hasMatch(before));
  final hasCoins = currency == Currency.lira && fraction?.length == 2 && fraction != '00';
  final spoken = switch (fraction) {
    null => isOrdinal ? _toOrdinal(number) : number,
    final minutes when isClock => '$number ${_spellFraction(minutes)}',
    final coins when hasCoins => '$number lira ${spellTurkish(int.parse(coins))} kuruş',
    '00' when unit != null => number,
    final rest when mark == '.' => '$number nokta ${_spellFraction(rest)}',
    final rest => '$number virgül ${_spellFraction(rest)}',
  };
  return [
    if (isNegative) 'eksi',
    if (isPercent) 'yüzde',
    if (unit == null || hasCoins) '$spoken$ending' else ...[spoken, '$unit${_afterUnit(ending)}'],
  ].join(' ');
}

String _spellFraction(String digits) {
  if (digits.length > _longestFraction) {
    return '${_spellFraction(digits.substring(0, 2))} küsur';
  }
  final zeros = digits.length - digits.replaceFirst(RegExp('^0+'), '').length;
  final value = int.parse(digits);
  return [...List.filled(zeros, _ones.first), if (value > 0) spellTurkish(value)].join(' ');
}

String _spellDigits(String digits) => digits.split('').map((d) => _ones[int.parse(d)]).join(' ');

String _toOrdinal(String number) {
  final words = number.split(' ');
  return [...words.take(words.length - 1), _ordinals[words.last] ?? words.last].join(' ');
}

String _afterUnit(String ending) =>
    ending.split('').map((letter) => _afterBackVowel[letter] ?? letter).join();
