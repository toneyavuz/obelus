import 'package:flutter/widgets.dart';

import '../language/generated/copy.dart';
import '../shared/pressable.dart';
import '../theme/look.dart';
import '../theme/type.dart';
import 'appearance-section.dart';
import 'assistant-section.dart';
import 'editor-section.dart';
import 'setting-view.dart';
import 'voice-section.dart';

const _listWidth = 176.0;

enum _Section { appearance, editor, assistant, voice }

final class SettingPage extends StatefulWidget {
  const SettingPage({required this.view, required this.desk, super.key});

  final SettingView view;
  final SettingDesk desk;

  @override
  State<SettingPage> createState() => _SettingPageState();
}

final class _SettingPageState extends State<SettingPage> {
  _Section _shown = _Section.appearance;

  static String _nameOf(Copy copy, _Section section) => switch (section) {
    _Section.appearance => copy.settingAppearance,
    _Section.editor => copy.settingEditor,
    _Section.assistant => copy.settingAssistantPage,
    _Section.voice => copy.settingVoice,
  };

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    final copy = Copy.of(context);
    final SettingPage(:view, :desk) = widget;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          width: _listWidth,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: look.side,
            border: Border(right: BorderSide(color: look.rule)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 2,
            children: [
              for (final section in _Section.values)
                _SectionName(
                  _nameOf(copy, section),
                  isShown: section == _shown,
                  onPressed: () => setState(() => _shown = section),
                ),
            ],
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsetsDirectional.fromSTEB(28, 20, 28, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 18,
              children: [
                Text(_nameOf(copy, _shown), style: Type.heading.copyWith(color: look.ink)),
                switch (_shown) {
                  _Section.appearance => AppearanceSection(view: view, onChanged: desk.change),
                  _Section.editor => EditorSection(view: view, onChanged: desk.change),
                  _Section.assistant => AssistantSection(view: view, desk: desk),
                  _Section.voice => VoiceSection(view: view, desk: desk),
                },
              ],
            ),
          ),
        ),
      ],
    );
  }
}

final class _SectionName extends StatelessWidget {
  const _SectionName(this.name, {required this.isShown, required this.onPressed});

  final String name;
  final bool isShown;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    return Pressable(
      onPressed: onPressed,
      label: name,
      isSelected: isShown,
      radius: 6,
      builder: (context, {required isHovered}) => Container(
        height: 30,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        alignment: AlignmentDirectional.centerStart,
        decoration: BoxDecoration(
          color: isShown
              ? look.chip
              : isHovered
              ? look.hover
              : null,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(name, style: Type.body.copyWith(color: look.ink)),
      ),
    );
  }
}
