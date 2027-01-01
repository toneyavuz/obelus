import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

final programPathProvider = Provider<String Function(String name)>((ref) => _pathInThisProgram);

String _pathInThisProgram(String name) {
  final folder = File(Platform.resolvedExecutable).parent;
  return Platform.isMacOS
      ? p.join(folder.parent.path, 'Helpers', name)
      : p.join(folder.path, 'bin', Platform.isWindows ? '$name.exe' : name);
}
