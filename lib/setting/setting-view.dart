import 'package:flutter/foundation.dart';
import 'package:obelus_core/obelus_core.dart';

import '../companion/sign-in.dart';
import '../voice/voice-choice.dart';
import 'settings.dart';

@immutable
final class AssistantView {
  const AssistantView({
    required this.assistant,
    required this.isInstalled,
    this.login,
    this.models = const [],
    this.model,
    this.signIn = SignInStage.idle,
  });

  factory AssistantView.fromJson(Json json) => AssistantView(
    assistant: Assistant.values.byName(json['assistant']! as String),
    isInstalled: json['isInstalled']! as bool,
    login: switch (json['login']) {
      {'plan': final String plan} => PlanLogin(plan),
      'paid' => const PaidLogin(),
      'none' => const NoLogin(),
      _ => null,
    },
    models: [
      for (final model in json['models']! as List<Object?>)
        if (model case {'id': final String id, 'name': final String name}) (id: id, name: name),
    ],
    model: json['model'] as String?,
    signIn: SignInStage.values.byName(json['signIn']! as String),
  );

  final Assistant assistant;
  final bool isInstalled;
  final Login? login;
  final List<AssistantModel> models;
  final String? model;
  final SignInStage signIn;

  Json toJson() => {
    'assistant': assistant.name,
    'isInstalled': isInstalled,
    'login': switch (login) {
      PlanLogin(:final plan) => {'plan': plan},
      PaidLogin() => 'paid',
      NoLogin() => 'none',
      null => null,
    },
    'models': [
      for (final AssistantModel(:id, :name) in models) {'id': id, 'name': name},
    ],
    'model': model,
    'signIn': signIn.name,
  };
}

@immutable
final class SettingView {
  const SettingView({
    required this.settings,
    required this.assistant,
    required this.fonts,
    required this.pack,
    required this.packBytes,
    required this.missingBytes,
  });

  factory SettingView.fromJson(Json json) => SettingView(
    settings: Settings.fromJson(json['settings']! as Json),
    assistant: AssistantView.fromJson(json['assistant']! as Json),
    fonts: (json['fonts']! as List<Object?>).cast<String>(),
    pack: switch (json['pack']) {
      'ready' => const ModelReady(),
      final int received => ModelDownloading(received),
      final other => ModelAbsent(hasFailed: other == 'failed'),
    },
    packBytes: json['packBytes']! as int,
    missingBytes: json['missingBytes']! as int,
  );

  final Settings settings;
  final AssistantView assistant;
  final List<String> fonts;
  final SpeechModelState pack;
  final int packBytes;
  final int missingBytes;

  Json toJson() => {
    'settings': settings.toJson(),
    'assistant': assistant.toJson(),
    'fonts': fonts,
    'pack': switch (pack) {
      ModelReady() => 'ready',
      ModelDownloading(:final receivedBytes) => receivedBytes,
      ModelAbsent(:final hasFailed) => hasFailed ? 'failed' : 'absent',
    },
    'packBytes': packBytes,
    'missingBytes': missingBytes,
  };
}

abstract interface class SettingDesk {
  void change(Settings settings);

  Future<Duration?> introduce(VoiceChoice voice);

  void downloadPack();

  void removePack();

  void signIn();

  void cancelSignIn();

  void lookAgain();
}
