import 'package:flutter/widgets.dart';

import '../language/generated/copy.dart';
import '../language/language.dart';
import '../shared/select.dart';
import '../theme/file-icon-theme.dart';
import '../theme/theme-catalog.dart';
import 'code-sample.dart';
import 'setting-form.dart';
import 'setting-view.dart';
import 'settings.dart';

final _languages = [for (final language in Language.values) (value: language, name: language.name)];

List<SelectOption<String>> _optionsOf(List<ThemeEntry> themes) => [
  for (final ThemeEntry(:id, :name) in themes) (value: id, name: name),
];

final class AppearanceSection extends StatelessWidget {
  const AppearanceSection({required this.view, required this.onChanged, super.key});

  final SettingView view;
  final ValueChanged<Settings> onChanged;

  @override
  Widget build(BuildContext context) {
    final copy = Copy.of(context);
    final SettingView(:settings) = view;
    return SettingForm([
      _ThemeRow(
        label: copy.settingTheme,
        groups: [
          [(value: Settings.systemTheme, name: copy.settingThemeSystem)],
          _optionsOf(darkThemes),
          _optionsOf(lightThemes),
        ],
        chosen: settings.theme,
        onChosen: (theme) => onChanged(settings.copyWith(theme: theme)),
      ),
      if (settings.followsSystem) ...[
        _ThemeRow(
          label: copy.settingDarkTheme,
          groups: [_optionsOf(darkThemes)],
          chosen: settings.darkTheme,
          onChosen: (theme) => onChanged(settings.copyWith(darkTheme: theme)),
        ),
        _ThemeRow(
          label: copy.settingLightTheme,
          groups: [_optionsOf(lightThemes)],
          chosen: settings.lightTheme,
          onChosen: (theme) => onChanged(settings.copyWith(lightTheme: theme)),
        ),
      ],
      SettingRow(
        label: copy.settingFileIcons,
        child: Select(
          label: copy.settingFileIcons,
          groups: [
            [
              for (final choice in IconThemeChoice.values)
                (
                  value: choice,
                  name: choice == IconThemeChoice.none ? copy.settingNoFileIcons : choice.label,
                ),
            ],
          ],
          chosen: settings.iconTheme,
          onChosen: (choice) => onChanged(settings.copyWith(iconTheme: choice)),
          isTriedOn: true,
        ),
      ),
      SettingRow(
        label: copy.settingLanguage,
        child: Select(
          label: copy.settingLanguage,
          groups: [_languages],
          chosen: settings.language,
          onChosen: (language) => onChanged(settings.copyWith(language: language)),
        ),
      ),
      const CodeSample(),
    ]);
  }
}

final class _ThemeRow extends StatelessWidget {
  const _ThemeRow({
    required this.label,
    required this.groups,
    required this.chosen,
    required this.onChosen,
  });

  final String label;
  final List<List<SelectOption<String>>> groups;
  final String chosen;
  final ValueChanged<String> onChosen;

  @override
  Widget build(BuildContext context) => SettingRow(
    label: label,
    child: Select(
      label: label,
      groups: groups,
      chosen: chosen,
      onChosen: onChosen,
      isTriedOn: true,
    ),
  );
}
