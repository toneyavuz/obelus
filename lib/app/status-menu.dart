import 'dart:async';
import 'dart:ui' show AppExitType;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:window_manager/window_manager.dart';

import '../companion/assistant-provider.dart';
import '../language/generated/copy.dart';
import '../project/project-provider.dart';
import '../setting/setting-opener.dart';
import '../shared/platform.dart';
import '../stage/ask-line.dart';
import '../voice/hearing.dart';

const _channel = MethodChannel('obelus/status');

enum StatusEntry { show, talk, silence, settings, quit }

final _talkEntryProvider = Provider<StatusEntry?>((ref) {
  if (ref.watch(currentProjectProvider) == null) return null;
  final isListening = ref.watch(hearingProvider.select((hearing) => hearing.isOn));
  return isListening ? StatusEntry.silence : StatusEntry.talk;
});

final class StatusMenu extends ConsumerStatefulWidget {
  const StatusMenu({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<StatusMenu> createState() => _StatusMenuState();
}

final class _StatusMenuState extends ConsumerState<StatusMenu> {
  @override
  void initState() {
    super.initState();
    if (!isMac) return;
    _channel.setMethodCallHandler(
      (call) => _choose(StatusEntry.values.byName(call.arguments as String)),
    );
    ref
      ..listenManual(_talkEntryProvider, (_, _) => _write())
      ..listenManual(assistantProvider, (_, _) => _write());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (isMac) _write();
  }

  Future<void> _choose(StatusEntry entry) async {
    if (entry case StatusEntry.show || StatusEntry.talk) {
      await windowManager.show();
      await windowManager.focus();
    }
    if (!mounted) return;
    switch (entry) {
      case StatusEntry.show:
        return;
      case StatusEntry.talk || StatusEntry.silence:
        await toggleMicrophone(context, ref);
      case StatusEntry.settings:
        await openSettings(context, ref);
      case StatusEntry.quit:
        await ServicesBinding.instance.exitApplication(AppExitType.cancelable);
    }
  }

  void _write() {
    final copy = Copy.of(context);
    final talk = ref.read(_talkEntryProvider);
    Map<String, String> entry(StatusEntry entry, String label, {String key = ''}) => {
      'id': entry.name,
      'label': label,
      'key': key,
    };
    unawaited(
      _channel.invokeMethod<void>('show', [
        [
          entry(StatusEntry.show, copy.statusShow),
          if (talk != null)
            entry(
              talk,
              talk == StatusEntry.talk
                  ? copy.statusTalk(ref.read(assistantProvider).label)
                  : copy.statusSilence,
            ),
        ],
        [entry(StatusEntry.settings, copy.settingOpen, key: ',')],
        [entry(StatusEntry.quit, copy.statusQuit, key: 'q')],
      ]),
    );
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
