import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:obelus_core/obelus_core.dart';

import 'settings.dart';

export 'settings.dart';

final class SettingStore extends Notifier<Settings> {
  SettingStore(this._file, this._initial);

  final JsonFile _file;
  final Settings _initial;

  static Future<SettingStore> open(JsonFile file) async {
    try {
      final stored = await file.read();
      if (stored is Json) return SettingStore(file, Settings.fromJson(stored));
    } on FormatException {
      return SettingStore(file, const Settings());
    }
    return SettingStore(file, const Settings());
  }

  @override
  Settings build() => _initial;

  void change(Settings Function(Settings) edit) {
    state = edit(state);
    _file.write(state.toJson).ignore();
  }

  Future<void> finish() => _file.finish();
}

final settingsProvider = NotifierProvider<SettingStore, Settings>(
  () => throw UnimplementedError('the settings are opened before the app starts'),
);
