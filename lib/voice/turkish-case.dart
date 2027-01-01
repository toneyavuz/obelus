const _dottedCapital = 'İ';
const _dotAbove = '\u0307';

bool _isTurkish(String locale) => locale.startsWith('tr');

String lowerCase(String text) => text.replaceAll(_dottedCapital, 'i$_dotAbove').toLowerCase();

String lowerCaseIn(String text, String locale) => _isTurkish(locale)
    ? text
          .replaceAll('I$_dotAbove', 'i')
          .replaceAll(_dottedCapital, 'i')
          .replaceAll('I', 'ı')
          .toLowerCase()
    : lowerCase(text);

String capitalizedIn(String text, String locale) {
  if (text.isEmpty) return text;
  final first = text[0];
  final capital = _isTurkish(locale) && first == 'i' ? _dottedCapital : first.toUpperCase();
  return '$capital${text.substring(1)}';
}
