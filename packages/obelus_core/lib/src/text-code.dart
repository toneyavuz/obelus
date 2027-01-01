import 'dart:convert';

const _byteOrderMark = '\uFEFF';

String decodeText(List<int> bytes) {
  final hasMark = bytes.length >= 3 && bytes[0] == 0xEF && bytes[1] == 0xBB && bytes[2] == 0xBF;
  final text = utf8.decode(bytes, allowMalformed: true);
  return hasMark ? '$_byteOrderMark$text' : text;
}
