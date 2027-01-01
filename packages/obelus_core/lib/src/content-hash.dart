import 'dart:convert';

import 'package:crypto/crypto.dart';

const _hashLength = 16;

String contentHash(List<int> content) => sha1.convert(content).toString().substring(0, _hashLength);

String textHash(String text) => contentHash(utf8.encode(text));
