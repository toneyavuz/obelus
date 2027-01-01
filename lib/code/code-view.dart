import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:obelus_core/obelus_core.dart';

final class CodeView {
  LineRange? Function()? readLines;

  LineRange? get lines => readLines?.call();
}

final codeViewProvider = Provider<CodeView>((ref) => CodeView());
