import 'package:flutter/widgets.dart';
import 'package:obelus_core/obelus_core.dart';

import '../companion/sign-in.dart';
import '../language/generated/copy.dart';
import '../shared/button.dart';
import '../shared/select.dart';
import '../theme/look.dart';
import 'setting-form.dart';
import 'setting-view.dart';

final class AssistantSection extends StatelessWidget {
  const AssistantSection({required this.view, required this.desk, super.key});

  final SettingView view;
  final SettingDesk desk;

  @override
  Widget build(BuildContext context) {
    final copy = Copy.of(context);
    final SettingView(:settings, assistant: AssistantView(:assistant, :models, :model)) = view;
    return SettingForm([
      SettingRow(
        label: copy.settingAssistant,
        note: copy.settingAssistantNote(assistant.label, assistant.maker),
        child: Select(
          label: copy.settingAssistant,
          groups: [
            [for (final other in Assistant.values) (value: other, name: other.label)],
          ],
          chosen: assistant,
          onChosen: (chosen) => desk.change(settings.copyWith(assistant: chosen)),
        ),
      ),
      if (models.isNotEmpty)
        SettingRow(
          label: copy.settingModel,
          note: assistant == Assistant.claude ? _describe(copy, model) : null,
          child: Select(
            label: copy.settingModel,
            groups: [
              [for (final AssistantModel(:id, :name) in models) (value: id, name: name)],
            ],
            chosen: model,
            onChosen: (chosen) =>
                desk.change(settings.copyWith(models: {...settings.models, assistant: chosen!})),
          ),
        ),
      _Account(view: view.assistant, desk: desk),
    ]);
  }

  static String? _describe(Copy copy, String? model) => switch (model) {
    'sonnet' => copy.settingModelSonnet,
    'opus' => copy.settingModelOpus,
    'haiku' => copy.settingModelHaiku,
    _ => null,
  };
}

final class _Account extends StatelessWidget {
  const _Account({required this.view, required this.desk});

  final AssistantView view;
  final SettingDesk desk;

  @override
  Widget build(BuildContext context) {
    final copy = Copy.of(context);
    final AssistantView(:assistant, :isInstalled, :login, :signIn) = view;
    final program = assistant.programName;
    if (!isInstalled) {
      return SettingRow(
        label: copy.settingAccount,
        note: copy.companionNotInstalled(program, assistant.homepage),
        child: ObelusButton(label: copy.settingLookAgain, onPressed: desk.lookAgain),
      );
    }
    if (login == null) return const SizedBox.shrink();
    final name = switch (login) {
      PlanLogin(:final plan) => plan,
      PaidLogin() => copy.settingAccountPaid,
      NoLogin() => copy.settingAccountNone,
    };
    final isWaiting = signIn == SignInStage.waiting;
    final action = login is NoLogin ? copy.settingSignIn : copy.settingAccountChange;
    return SettingRow(
      label: copy.settingAccount,
      note: switch (signIn) {
        SignInStage.waiting => copy.settingSignInWaiting,
        SignInStage.failed => copy.settingSignInFailed,
        SignInStage.idle => [
          if (login is PlanLogin) copy.settingAccountNote,
          if (login is PaidLogin) copy.companionPaidLogin(program),
          copy.settingAccountChangeNote(action, program),
        ].join('\n\n'),
      },
      noteColor: signIn == SignInStage.failed ? Look.of(context).danger : null,
      child: Row(
        spacing: 14,
        children: [
          Flexible(child: SettingFact(name)),
          ObelusButton(
            label: isWaiting ? copy.cancel : action,
            onPressed: isWaiting ? desk.cancelSignIn : desk.signIn,
          ),
        ],
      ),
    );
  }
}
