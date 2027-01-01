import 'dart:io';

import 'package:path/path.dart' as p;

import 'failure.dart';

final class DataFolderHold {
  const DataFolderHold._(this._file);

  final RandomAccessFile _file;

  static Future<DataFolderHold> take(String dataFolder) async {
    final file = await File(p.join(dataFolder, 'obelus.lock')).create(recursive: true);
    final opened = await file.open(mode: FileMode.append);
    try {
      return DataFolderHold._(await opened.lock());
    } on FileSystemException {
      await opened.close();
      throw const ObelusFailure(FailureCode.dataFolderHeld);
    }
  }

  Future<void> release() => _file.close();
}
