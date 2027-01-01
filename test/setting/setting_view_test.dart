import 'dart:ui' show Brightness;

import 'package:flutter_test/flutter_test.dart';
import 'package:obelus/language/language.dart';
import 'package:obelus/companion/sign-in.dart';
import 'package:obelus/setting/setting-view.dart';
import 'package:obelus/setting/settings.dart';
import 'package:obelus/voice/voice-choice.dart';
import 'package:obelus_core/obelus_core.dart';

void main() {
  test('arrives in the other window as it was sent', () {
    for (final pack in [
      const ModelReady(),
      const ModelDownloading(42),
      const ModelAbsent(),
      const ModelAbsent(hasFailed: true),
    ]) {
      final sent = SettingView(
        settings: const Settings(
          language: Language.arabic,
          theme: 'dracula',
          darkTheme: 'nord',
          lightTheme: 'github-light',
          font: 'Menlo',
          fontSize: 18,
          lineHeight: 1.4,
          hasLigatures: true,
          assistant: Assistant.codex,
          models: {Assistant.codex: 'terra'},
          voice: VoiceChoice.man2,
        ),
        assistant: const AssistantView(
          assistant: Assistant.codex,
          isInstalled: true,
          login: PlanLogin('ChatGPT Plus'),
          models: [(id: 'terra', name: 'Terra')],
          model: 'terra',
          signIn: SignInStage.waiting,
        ),
        fonts: const ['Menlo'],
        pack: pack,
        packBytes: 720,
        missingBytes: 700,
      );
      final received = SettingView.fromJson(sent.toJson());
      expect(received.toJson(), sent.toJson());
      expect(received.pack.runtimeType, pack.runtimeType);
      expect(received.settings.voice, VoiceChoice.man2);
      expect(received.settings.theme, 'dracula');
      expect(received.fonts, ['Menlo']);
      expect((received.assistant.login! as PlanLogin).plan, 'ChatGPT Plus');
    }
  });

  test('keeps what it can of settings from another version', () {
    final settings = Settings.fromJson({
      'theme': 'sepia',
      'darkTheme': 'github-light',
      'assistant': 'copilot',
      'models': {'codex': 'terra', 'copilot': 'x', 'gemini': 7},
      'voice': 7,
      'fontSize': 90,
      'lineHeight': 'tall',
    });
    expect(settings.theme, Settings.defaultDarkTheme);
    expect(settings.darkTheme, Settings.defaultDarkTheme);
    expect(settings.lineHeight, Settings.defaultLineHeight);
    expect(settings.assistant, isNull);
    expect(settings.models, const {Assistant.codex: 'terra'});
    expect(settings.voice, VoiceChoice.woman4);
    expect(settings.fontSize, Settings.largestFontSize);
    expect(settings.language, Language.english);
  });

  test('wears the dark theme of VS Code, by day and by night, until another is chosen', () {
    for (final settings in [
      const Settings(),
      Settings.fromJson(const {'language': 'tr'}),
    ]) {
      expect(settings.themeOn(Brightness.dark), 'dark-2026');
      expect(settings.themeOn(Brightness.light), 'dark-2026');
      final synced = settings.copyWith(theme: Settings.systemTheme);
      expect(synced.themeOn(Brightness.dark), 'dark-2026');
      expect(synced.themeOn(Brightness.light), 'light-2026');
    }
  });

  test('wears the theme for the time of day while it follows the system', () {
    const settings = Settings(
      theme: Settings.systemTheme,
      darkTheme: 'dracula',
      lightTheme: 'quiet-light',
    );
    expect(settings.themeOn(Brightness.dark), 'dracula');
    expect(settings.themeOn(Brightness.light), 'quiet-light');
    expect(settings.copyWith(theme: 'nord').themeOn(Brightness.light), 'nord');
  });
}
