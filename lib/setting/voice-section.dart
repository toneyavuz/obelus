import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:obelus_core/obelus_core.dart';

import '../language/generated/copy.dart';
import '../shared/button.dart';
import '../shared/confirm-dialog.dart';
import '../shared/field-size.dart';
import '../shared/format.dart';
import '../shared/icon.dart';
import '../shared/select.dart';
import '../theme/look.dart';
import '../voice/voice-choice.dart';
import 'setting-form.dart';
import 'setting-view.dart';
import 'voice-wave.dart';

final class VoiceSection extends StatelessWidget {
  const VoiceSection({required this.view, required this.desk, super.key});

  final SettingView view;
  final SettingDesk desk;

  @override
  Widget build(BuildContext context) {
    final copy = Copy.of(context);
    final assistant = view.assistant.assistant.label;
    final hasNaturalVoice =
        view.pack is ModelReady &&
        NaturalVoiceModel.languages.contains(view.settings.language.code);
    return SettingForm([
      SettingRow(
        label: copy.settingAssistantVoice(assistant),
        child: _Voices(
          assistant: assistant,
          voices: hasNaturalVoice ? VoiceChoice.values : const [VoiceChoice.computer],
          chosen: hasNaturalVoice ? view.settings.voice : VoiceChoice.computer,
          introduce: desk.introduce,
        ),
      ),
      SettingGroup(copy.settingSpeechModels),
      SettingRow(label: copy.settingListening, child: SettingFact(whisperName)),
      SettingRow(label: copy.settingSpeaking, child: const SettingFact(NaturalVoiceModel.name)),
      _Disk(view: view, desk: desk),
    ]);
  }
}

final class _Voices extends StatefulWidget {
  const _Voices({
    required this.assistant,
    required this.voices,
    required this.chosen,
    required this.introduce,
  });

  final String assistant;
  final List<VoiceChoice> voices;
  final VoiceChoice chosen;
  final Future<Duration?> Function(VoiceChoice voice) introduce;

  @override
  State<_Voices> createState() => _VoicesState();
}

final class _VoicesState extends State<_Voices> with SingleTickerProviderStateMixin {
  late final _spoken = AnimationController(vsync: this);
  Object? _latest;

  @override
  void dispose() {
    _spoken.dispose();
    super.dispose();
  }

  Future<void> _introduce(VoiceChoice voice) async {
    final introduction = _latest = Object();
    _spoken.value = 0;
    final length = await widget.introduce(voice);
    if (!mounted || introduction != _latest || length == null) return;
    await _spoken.animateTo(1, duration: length);
    if (mounted && introduction == _latest) _spoken.value = 0;
  }

  static String _nameOf(Copy copy, VoiceChoice voice) {
    final kind = switch (voice.kind) {
      null => null,
      VoiceKind.woman => copy.voiceWoman,
      VoiceKind.man => copy.voiceMan,
    };
    if (kind == null) return copy.voiceComputer;
    final others = VoiceChoice.values.where((other) => other.kind == voice.kind).toList();
    return copy.voiceNumbered(kind, others.indexOf(voice) + 1);
  }

  @override
  Widget build(BuildContext context) {
    final copy = Copy.of(context);
    final _Voices(:assistant, :voices, :chosen) = widget;
    return Row(
      spacing: 8,
      children: [
        Select(
          label: copy.settingAssistantVoice(assistant),
          groups: [
            [for (final voice in voices) (value: voice, name: _nameOf(copy, voice))],
          ],
          chosen: chosen,
          onChosen: (voice) => unawaited(_introduce(voice)),
        ),
        IconAction(
          glyph: Glyph.play,
          tooltip: copy.voicePlay,
          size: fieldHeight,
          onPressed: () => unawaited(_introduce(chosen)),
        ),
        Expanded(
          child: VoiceWave(voice: chosen, spoken: _spoken),
        ),
      ],
    );
  }
}

final class _Disk extends StatelessWidget {
  const _Disk({required this.view, required this.desk});

  final SettingView view;
  final SettingDesk desk;

  Future<void> _remove(BuildContext context) async {
    final copy = Copy.of(context);
    final isConfirmed = await confirm(
      context,
      Confirmation(
        question: copy.voiceModelRemoveQuestion,
        consequence: copy.voiceModelRemoveConsequence(formatMegabytes(context, view.packBytes)),
        action: copy.remove,
        cancel: copy.cancel,
      ),
    );
    if (isConfirmed) desk.removePack();
  }

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    final copy = Copy.of(context);
    final size = formatMegabytes(context, view.packBytes);
    final (fact, action, act) = switch (view.pack) {
      ModelReady() => (size, copy.remove, () => unawaited(_remove(context))),
      ModelDownloading(:final receivedBytes) => (
        '${formatMegabytes(context, receivedBytes)} / $size',
        copy.cancel,
        desk.removePack,
      ),
      ModelAbsent(:final hasFailed) => (
        formatMegabytes(context, view.missingBytes),
        hasFailed ? copy.voiceModelRetry : copy.voiceModelDownload,
        desk.downloadPack,
      ),
    };
    final hasFailed = switch (view.pack) {
      ModelAbsent(:final hasFailed) => hasFailed,
      _ => false,
    };
    return SettingRow(
      label: copy.settingDisk,
      note: hasFailed ? copy.voiceModelDownloadFailed : copy.settingSpeechLocal,
      noteColor: hasFailed ? look.danger : null,
      child: Row(
        spacing: 14,
        children: [
          SettingFact(fact),
          if (view.pack case ModelDownloading(:final receivedBytes))
            Expanded(child: _Progress(receivedBytes / view.packBytes)),
          ObelusButton(label: action, onPressed: act),
        ],
      ),
    );
  }
}

final class _Progress extends StatelessWidget {
  const _Progress(this.share);

  final double share;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    return Container(
      height: 6,
      alignment: AlignmentDirectional.centerStart,
      decoration: BoxDecoration(color: look.chip, borderRadius: BorderRadius.circular(3)),
      child: FractionallySizedBox(
        widthFactor: share.clamp(0, 1),
        child: Container(
          decoration: BoxDecoration(color: look.gold, borderRadius: BorderRadius.circular(3)),
        ),
      ),
    );
  }
}
