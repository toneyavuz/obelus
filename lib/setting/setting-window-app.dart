import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../app/app-frame.dart';
import '../theme/looks.dart';
import '../voice/voice-choice.dart';
import 'setting-page.dart';
import 'setting-view.dart';
import 'setting-window.dart';
import 'settings.dart';

final class SettingWindowApp extends StatefulWidget {
  const SettingWindowApp({required this.looks, super.key});

  final Looks looks;

  @override
  State<SettingWindowApp> createState() => _SettingWindowAppState();
}

final class _SettingWindowAppState extends State<SettingWindowApp> {
  SettingView? _view;

  @override
  void initState() {
    super.initState();
    settingChannel.setMethodCallHandler((call) async {
      if (call.method == 'show') {
        setState(() => _view = SettingView.fromJson(jsonOf(call.arguments)));
      }
    });
    unawaited(settingChannel.invokeMethod<void>('begin'));
  }

  @override
  Widget build(BuildContext context) {
    final view = _view;
    if (view == null) return const SizedBox.shrink();
    return AppFrame(
      looks: widget.looks,
      settings: view.settings,
      language: view.settings.language,
      home: CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.escape): () =>
              unawaited(settingChannel.invokeMethod<void>('close')),
        },
        child: Focus(
          autofocus: true,
          child: SettingPage(view: view, desk: const _DistantSettingDesk()),
        ),
      ),
    );
  }
}

final class _DistantSettingDesk implements SettingDesk {
  const _DistantSettingDesk();

  @override
  void change(Settings settings) => _ask('change', settings.toJson());

  @override
  Future<Duration?> introduce(VoiceChoice voice) async {
    final length = await settingChannel.invokeMethod<int>('introduce', voice.name);
    return length == null ? null : Duration(milliseconds: length);
  }

  @override
  void downloadPack() => _ask('downloadPack');

  @override
  void removePack() => _ask('removePack');

  @override
  void signIn() => _ask('signIn');

  @override
  void cancelSignIn() => _ask('cancelSignIn');

  @override
  void lookAgain() => _ask('lookAgain');

  void _ask(String request, [Object? subject]) =>
      unawaited(settingChannel.invokeMethod<void>(request, subject));
}
