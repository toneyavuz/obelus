final _mark = RegExp(r'[*_#]+');
final _nameBorder = RegExp(r'(?<=\p{Ll})(?=\p{Lu})|(?<=\p{L})[_/](?=\p{L})', unicode: true);
final _call = RegExp(r'\(\)');

String spokenForm(String sentence) => sentence
    .replaceAll('`', '')
    .replaceAll(_nameBorder, ' ')
    .replaceAll(_mark, ' ')
    .replaceAll(_call, '')
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim();
