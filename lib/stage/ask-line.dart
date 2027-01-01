import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart'
    show InputBorder, InputDecoration, Material, TextField;
import 'package:obelus_core/obelus_core.dart';

import '../app/command.dart';
import '../companion/assistant-provider.dart';
import '../companion/companion.dart';
import '../language/generated/copy.dart';
import '../project/project-provider.dart';
import '../setting/setting-store.dart';
import '../shared/icon.dart';
import '../shared/pressable.dart';
import '../theme/type.dart';
import '../voice/grammar.dart';
import '../voice/hearing-state.dart';
import '../voice/hearing.dart';
import '../voice/speaker.dart';
import '../voice/speech-model-offer.dart';
import '../voice/speech-model-provider.dart';
import '../voice/voice-choice.dart';
import '../voice/voice-session.dart';
import '../walk/performer.dart';
import '../walk/walk.dart';
import '../theme/look.dart';
import 'stage-layout.dart';

final askFocusProvider = Provider<FocusNode>((ref) {
  final node = FocusNode(debugLabel: 'ask');
  ref.onDispose(node.dispose);
  return node;
});

final class AskText extends Notifier<String> {
  @override
  String build() => '';

  void write(String text) => state = text;
}

final askTextProvider = NotifierProvider<AskText, String>(AskText.new);

final class AskLine extends ConsumerStatefulWidget {
  const AskLine({super.key});

  @override
  ConsumerState<AskLine> createState() => _AskLineState();
}

final class _AskLineState extends ConsumerState<AskLine> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _ask() {
    final text = _controller.text.trim();
    if (text.isEmpty) return ref.read(performerProvider.notifier).goOn();
    _controller.clear();
    ref.read(askTextProvider.notifier).write('');
    ref.read(companionProvider.notifier).say(text);
  }

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    final copy = Copy.of(context);
    final focus = ref.watch(askFocusProvider);
    return Row(
      children: [
        const SizedBox(
          width: StageLayout.margin,
          child: Center(child: MicrophoneButton()),
        ),
        Expanded(
          child: CallbackShortcuts(
            bindings: {const SingleActivator(LogicalKeyboardKey.escape): focus.unfocus},
            child: ListenableBuilder(
              listenable: focus,
              builder: (context, child) => Container(
                height: 44,
                constraints: const BoxConstraints(maxWidth: 720),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                alignment: AlignmentDirectional.centerStart,
                decoration: BoxDecoration(
                  color: look.raised,
                  border: Border.all(color: focus.hasFocus ? look.pointEdge : look.edge),
                  borderRadius: BorderRadius.circular(22),
                ),
                child: child,
              ),
              child: Material(
                color: const Color(0x00000000),
                child: TextField(
                  controller: _controller,
                  focusNode: focus,
                  onChanged: ref.read(askTextProvider.notifier).write,
                  onSubmitted: (_) {
                    _ask();
                    focus.requestFocus();
                  },
                  cursorColor: look.person,
                  style: Type.body.copyWith(color: look.ink, fontSize: 15, letterSpacing: 0),
                  decoration: InputDecoration(
                    isCollapsed: true,
                    border: InputBorder.none,
                    hintText: copy.stageAsk,
                    hintStyle: Type.body.copyWith(
                      color: look.inkFaint,
                      fontSize: 15,
                      letterSpacing: 0,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 24),
        const _Rooms(),
        const SizedBox(width: 24),
      ],
    );
  }
}

Future<void> toggleTalk(BuildContext context, WidgetRef ref) async {
  if (ref.read(speakerProvider)) return ref.read(companionProvider.notifier).interrupt();
  await toggleMicrophone(context, ref);
}

Future<void> toggleMicrophone(BuildContext context, WidgetRef ref) async {
  final voice = ref.read(voiceSessionProvider);
  if (ref.read(hearingProvider).isOn) return voice.toggle();
  final canHear = ref.read(hearingPlaceProvider(ref.read(grammarProvider).locale)) != null;
  final settings = ref.read(settingsProvider.notifier);
  final wantsNaturalVoice = ref.read(settingsProvider).voice != VoiceChoice.computer;
  if (ref.read(speechModelStateProvider) is ModelAbsent && (wantsNaturalVoice || !canHear)) {
    final isAccepted = await offerSpeechModel(
      context,
      ref,
      refusal: canHear ? Copy.of(context).voiceModelLater : null,
    );
    if (!isAccepted && canHear) {
      settings.change((settings) => settings.copyWith(voice: VoiceChoice.computer));
    }
  }
  if (canHear) await voice.toggle();
}

final class MicrophoneButton extends ConsumerWidget {
  const MicrophoneButton({super.key});

  static const _size = 48.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final look = Look.of(context);
    final copy = Copy.of(context);
    final stage = ref.watch(hearingProvider.select((hearing) => hearing.stage));
    final isSpeaking = ref.watch(speakerProvider);
    final isOn = stage != HearingStage.off;
    final (color, ink, glyph, tip) = switch (null) {
      _ when isSpeaking => (look.gold, look.onGold, Glyph.stop, copy.voiceHush),
      _ when isOn => (look.pointEdge, look.room, Glyph.microphone, copy.voiceTurnOff),
      _ => (
        look.raised,
        look.ink,
        Glyph.microphone,
        copy.stageTalk(ref.watch(assistantProvider).label),
      ),
    };
    return Pressable(
      onPressed: () => unawaited(toggleTalk(context, ref)),
      tooltip: '$tip (${copy.stageSpaceKey})',
      isSelected: isOn,
      radius: _size / 2,
      builder: (context, {required isHovered}) => AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        width: _size,
        height: _size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: color,
          border: Border.all(
            color: isOn || isSpeaking ? color : (isHovered ? look.inkSoft : look.edge),
            width: 1.5,
          ),
          shape: BoxShape.circle,
          boxShadow: isOn && !isSpeaking
              ? [BoxShadow(color: color.withValues(alpha: 0.35), blurRadius: 18, spreadRadius: 2)]
              : null,
        ),
        child: ObelusIcon(glyph, size: 24, color: ink),
      ),
    );
  }
}

final class _Rooms extends ConsumerWidget {
  const _Rooms();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final look = Look.of(context);
    final copy = Copy.of(context);
    final room = ref.watch(roomProvider.select((state) => state.room));
    final notes = ref.watch(notesProvider).length;
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 4,
      children: [
        for (final (target, label) in [
          (Room.code, copy.stageCode),
          (Room.map, copy.stageMap),
          (Room.notes, notes == 0 ? copy.stageNotes : '${copy.stageNotes} $notes'),
          (Room.talk, copy.stageConversation),
        ])
          Pressable(
            onPressed: () => ref.read(commandsProvider).enter(target),
            label: label,
            isSelected: room == target,
            builder: (context, {required isHovered}) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              child: Text(
                label,
                style: Type.body.copyWith(
                  color: room == target
                      ? look.goldInk
                      : isHovered
                      ? look.ink
                      : look.inkSoft,
                  fontWeight: Type.medium,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
