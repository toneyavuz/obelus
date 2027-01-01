enum SpanStyle { plain, code, strong }

typedef StyledSpan = ({SpanStyle style, String text});

final _marked = RegExp(r'`([^`\n]+)`|\*\*([^*\n]+)\*\*');

List<StyledSpan> readSpans(String text) {
  final spans = <StyledSpan>[];
  var at = 0;
  for (final match in _marked.allMatches(text)) {
    if (match.start > at) {
      spans.add((style: SpanStyle.plain, text: text.substring(at, match.start)));
    }
    spans.add(switch (match[1]) {
      final code? => (style: SpanStyle.code, text: code),
      null => (style: SpanStyle.strong, text: match[2]!),
    });
    at = match.end;
  }
  if (at < text.length) spans.add((style: SpanStyle.plain, text: text.substring(at)));
  return spans;
}
