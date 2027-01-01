enum Currency { lira, dollar, euro }

typedef WrittenAmount = ({
  bool isNegative,
  int? whole,
  String digits,
  String mark,
  String? fraction,
  bool isPercent,
  Currency? currency,
  bool isOrdinal,
  String ending,
});

typedef AmountWords = ({
  String Function(WrittenAmount amount, String before) amount,
  String Function(int day, int month, int year) date,
  String Function(int value) number,
  String point,
  Map<String, String> signs,
});

const _currencies = {
  '₺': Currency.lira,
  'TL': Currency.lira,
  'TRY': Currency.lira,
  r'$': Currency.dollar,
  'USD': Currency.dollar,
  '€': Currency.euro,
  'EUR': Currency.euro,
};

const _mostDigits = 15;

final _isoDate = RegExp(r'\b(\d{4})-(\d{2})-(\d{2})\b');
final _dottedDate = RegExp(r'\b(\d{1,2})\.(\d{1,2})\.(\d{4})\b');
final _chain = RegExp(r'\b(?!\d{1,3}(?:\.\d{3})+\b)\d+(?:\.\d+){2,}\b');
final _nameWithDigits = RegExp(r'(?<=\p{L})(?=\d)', unicode: true);

RegExp amountPattern({required String thousands, required String ordinal}) => RegExp(
  r'(?<![\p{L}\p{N}])(?<sign>[-−])?'
  r'(?<before>[%$€₺]\s?)?'
  '(?<whole>\\d{1,3}(?:[$thousands]\\d{3})+(?!\\d)|\\d+)'
  r'(?:(?<mark>[.,:])(?<fraction>\d+))?'
  '(?<ordinal>$ordinal)?'
  r'(?<after>\s?(?:[%$€₺]|(?:TL|TRY|USD|EUR)(?!\p{L})))?'
  "(?:['’](?<ending>\\p{Ll}+))?",
  unicode: true,
);

String speakAmounts(String text, RegExp pattern, AmountWords words) {
  var spoken = text
      .replaceAllMapped(_isoDate, (date) => _speakDate(date, words, day: 3, month: 2, year: 1))
      .replaceAllMapped(_dottedDate, (date) => _speakDate(date, words, day: 1, month: 2, year: 3))
      .replaceAllMapped(_chain, (chain) => _speakChain(chain[0]!, words))
      .replaceAll(_nameWithDigits, ' ');
  spoken = spoken.replaceAllMapped(pattern, (match) {
    final amount = _read(match as RegExpMatch);
    return words.amount(amount, spoken.substring(0, match.start));
  });
  for (final MapEntry(key: sign, value: word) in words.signs.entries) {
    spoken = spoken.replaceAll(sign, word);
  }
  return spoken.replaceAll(RegExp(r'\s+'), ' ').trim();
}

String _speakDate(
  Match date,
  AmountWords words, {
  required int day,
  required int month,
  required int year,
}) {
  final number = int.parse(date[month]!);
  if (number < 1 || number > 12) return _speakChain(date[0]!, words);
  return words.date(int.parse(date[day]!), number, int.parse(date[year]!));
}

String _speakChain(String chain, AmountWords words) => chain
    .split(RegExp('[.-]'))
    .map((part) => words.number(int.parse(part)))
    .join(' ${words.point} ');

WrittenAmount _read(RegExpMatch match) {
  final digits = match.namedGroup('whole')!.replaceAll(RegExp('[.,]'), '');
  final unit = (match.namedGroup('before') ?? match.namedGroup('after') ?? '').trim();
  return (
    isNegative: match.namedGroup('sign') != null,
    whole: digits.length > _mostDigits ? null : int.parse(digits),
    digits: digits,
    mark: match.namedGroup('mark') ?? '',
    fraction: match.namedGroup('fraction'),
    isPercent: unit == '%',
    currency: _currencies[unit],
    isOrdinal: match.namedGroup('ordinal') != null,
    ending: match.namedGroup('ending') ?? '',
  );
}
