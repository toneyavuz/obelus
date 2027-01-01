import 'line-range.dart';

final _afterLineEnd = RegExp(r'(?<=\n)');

String replaceLines(String text, LineRange range, List<String> replacement) {
  final lines = text.split(_afterLineEnd);
  final ending = text.contains('\r\n') ? '\r\n' : '\n';
  final replaced = lines.sublist(range.startLine - 1, range.endLine);
  final hasEnding = replaced.last.endsWith('\n');
  final written = [
    for (final (index, line) in replacement.indexed)
      index == replacement.length - 1 && !hasEnding ? line : line + ending,
  ];
  return [...lines.take(range.startLine - 1), ...written, ...lines.skip(range.endLine)].join();
}
