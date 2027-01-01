import 'dart:io';

import 'package:path/path.dart' as p;

const dataFolderVariable = 'OBELUS_DATA';

const _folderName = String.fromEnvironment('OBELUS_FOLDER', defaultValue: 'Obelus');

String dataFolderOf(Map<String, String> environment) {
  final chosen = environment[dataFolderVariable];
  if (chosen != null && chosen.isNotEmpty) return p.absolute(chosen);
  if (Platform.isWindows) return p.join(environment['APPDATA']!, _folderName);
  final home = environment['HOME']!;
  if (Platform.isMacOS) return p.join(home, 'Library', 'Application Support', _folderName);
  return p.join(
    environment['XDG_DATA_HOME'] ?? p.join(home, '.local', 'share'),
    _folderName.toLowerCase(),
  );
}
