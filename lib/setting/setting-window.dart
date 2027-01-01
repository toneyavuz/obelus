import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:obelus_core/obelus_core.dart';

import '../theme/look.dart';
import '../voice/voice-choice.dart';
import 'setting-desk.dart';
import 'setting-view.dart';
import 'settings.dart';

const settingChannel = MethodChannel('obelus/settings');

final settingWindowProvider = Provider<SettingWindow>(SettingWindow.new);

final class SettingWindow {
  SettingWindow(this._ref) {
    settingChannel.setMethodCallHandler(_answer);
    _ref.listen(settingViewProvider, (_, view) => unawaited(_show(view)));
  }

  final Ref _ref;

  Future<void> open() => settingChannel.invokeMethod('open');

  Future<void> dress({required String title, required Look look}) => settingChannel.invokeMethod(
    'dress',
    {'title': title, 'isDark': look.isDark, 'room': look.room.toARGB32() & 0xFFFFFF},
  );

  Future<Object?> _answer(MethodCall call) async {
    final desk = _ref.read(settingDeskProvider);
    switch (call.method) {
      case 'begin':
        await _show(_ref.read(settingViewProvider));
      case 'change':
        desk.change(Settings.fromJson(jsonOf(call.arguments)));
      case 'introduce':
        final voice = VoiceChoice.values.byName(call.arguments as String);
        return (await desk.introduce(voice))?.inMilliseconds;
      case 'downloadPack':
        desk.downloadPack();
      case 'removePack':
        desk.removePack();
      case 'signIn':
        desk.signIn();
      case 'cancelSignIn':
        desk.cancelSignIn();
      case 'lookAgain':
        desk.lookAgain();
      default:
        throw MissingPluginException(call.method);
    }
    return null;
  }

  Future<void> _show(SettingView view) => settingChannel.invokeMethod('show', view.toJson());
}

Json jsonOf(Object? message) => {
  for (final MapEntry(:key, :value) in (message! as Map<Object?, Object?>).entries)
    key! as String: value is Map ? jsonOf(value) : value,
};
