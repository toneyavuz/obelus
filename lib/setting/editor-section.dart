import 'package:flutter/widgets.dart';

import '../language/generated/copy.dart';
import '../shared/check-box.dart';
import '../shared/number-field.dart';
import '../shared/select.dart';
import '../theme/code-font.dart';
import '../theme/type.dart';
import 'code-sample.dart';
import 'setting-form.dart';
import 'setting-view.dart';
import 'settings.dart';

final class EditorSection extends StatelessWidget {
  const EditorSection({required this.view, required this.onChanged, super.key});

  final SettingView view;
  final ValueChanged<Settings> onChanged;

  @override
  Widget build(BuildContext context) {
    final copy = Copy.of(context);
    final SettingView(:settings, :fonts) = view;
    return SettingForm([
      SettingRow(
        label: copy.settingFont,
        child: Select(
          label: copy.settingFont,
          groups: [
            [for (final font in CodeFont.bundled) (value: font, name: font)],
            [
              for (final font in fonts)
                if (!CodeFont.bundled.contains(font)) (value: font, name: font),
            ],
          ],
          chosen: settings.font,
          onChosen: (font) => onChanged(settings.copyWith(font: font)),
          isTriedOn: true,
        ),
      ),
      SettingRow(
        label: copy.settingFontSize,
        child: Row(
          spacing: 12,
          children: [
            NumberField(
              label: copy.settingFontSize,
              moreLabel: copy.menuLargerFont,
              lessLabel: copy.menuSmallerFont,
              value: settings.fontSize,
              least: Settings.smallestFontSize,
              most: Settings.largestFontSize,
              onChanged: (size) => onChanged(settings.copyWith(fontSize: size.round())),
            ),
            const SizedBox(width: 4),
            Text('${copy.settingLineHeight}:', style: Type.body),
            NumberField(
              label: copy.settingLineHeight,
              moreLabel: copy.settingLineHeightMore,
              lessLabel: copy.settingLineHeightLess,
              value: settings.lineHeight,
              least: Settings.smallestLineHeight,
              most: Settings.largestLineHeight,
              step: 0.1,
              onChanged: (height) => onChanged(settings.copyWith(lineHeight: height.toDouble())),
            ),
          ],
        ),
      ),
      CheckBox(
        label: copy.settingLigatures,
        isChecked: settings.hasLigatures,
        onChanged: (hasLigatures) => onChanged(settings.copyWith(hasLigatures: hasLigatures)),
      ),
      const CodeSample(),
    ]);
  }
}
