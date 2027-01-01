import 'package:obelus/setting/setting-view.dart';
import 'package:obelus/setting/settings.dart';
import 'package:obelus_core/obelus_core.dart';

const claudeView = AssistantView(
  assistant: Assistant.claude,
  isInstalled: true,
  login: PlanLogin('Claude Team'),
  models: [
    (id: 'sonnet', name: 'Sonnet'),
    (id: 'opus', name: 'Opus'),
    (id: 'haiku', name: 'Haiku'),
  ],
  model: 'sonnet',
);

SettingView settingViewOf(
  Settings settings, {
  SpeechModelState pack = const ModelReady(),
  AssistantView assistant = claudeView,
}) => SettingView(
  settings: settings,
  assistant: assistant,
  fonts: const ['Google Sans Code', 'JetBrains Mono', 'Menlo'],
  pack: pack,
  packBytes: 720000000,
  missingBytes: 700000000,
);
