import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:obelus_core/obelus_core.dart';

import '../companion/assistant-provider.dart';
import '../companion/companion.dart';
import '../companion/sign-in.dart';
import '../language/generated/copy.dart';
import '../language/language-provider.dart';
import '../theme/system-font.dart';
import '../voice/hearing.dart';
import '../voice/speech-model-provider.dart';
import '../voice/voice-choice.dart';
import '../walk/performer.dart';
import 'setting-store.dart';
import 'setting-view.dart';

final _assistantViewProvider = Provider<AssistantView>((ref) {
  final assistant = ref.watch(assistantProvider);
  final programs = ref.watch(programsProvider).value;
  return AssistantView(
    assistant: assistant,
    isInstalled: programs?.containsKey(assistant) ?? true,
    login: ref.watch(loginProvider(assistant)).value,
    models: ref.watch(modelsProvider(assistant)).value ?? const [],
    model: ref.watch(chosenModelProvider(assistant)).value,
    signIn: ref.watch(signInProvider),
  );
});

final settingViewProvider = Provider<SettingView>((ref) {
  final pack = ref.watch(speechModelStateProvider);
  final SpeechModel(:totalBytes, :missingBytes) = ref.watch(speechModelProvider);
  return SettingView(
    settings: ref.watch(settingsProvider),
    assistant: ref.watch(_assistantViewProvider),
    fonts: ref.watch(systemFontsProvider).value ?? const [],
    pack: pack,
    packBytes: totalBytes,
    missingBytes: missingBytes,
  );
});

final settingDeskProvider = Provider<SettingDesk>(_ProgramSettingDesk.new);

final class _ProgramSettingDesk implements SettingDesk {
  const _ProgramSettingDesk(this._ref);

  final Ref _ref;

  @override
  void change(Settings settings) => _ref.read(settingsProvider.notifier).change((_) => settings);

  @override
  Future<Duration?> introduce(VoiceChoice voice) {
    _ref.read(companionProvider.notifier).interrupt();
    _ref.read(settingsProvider.notifier).change((settings) => settings.copyWith(voice: voice));
    final words = lookupCopy(_ref.read(languageProvider).locale)
        .voiceSample(_ref.read(assistantProvider).label);
    return _ref.read(performerProvider.notifier).introduce(words);
  }

  @override
  void downloadPack() => unawaited(_ref.read(speechModelProvider).download());

  @override
  void removePack() => unawaited(_removePack());

  @override
  void signIn() => unawaited(_ref.read(signInProvider.notifier).begin());

  @override
  void cancelSignIn() => _ref.read(signInProvider.notifier).cancel();

  @override
  void lookAgain() => _ref.invalidate(programsProvider);

  Future<void> _removePack() async {
    await _ref.read(hearingProvider.notifier).release();
    await _ref.read(speechModelProvider).remove();
  }
}
