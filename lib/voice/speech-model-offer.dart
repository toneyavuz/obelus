import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:obelus_core/obelus_core.dart';

import '../companion/assistant-provider.dart';
import '../language/generated/copy.dart';
import '../shared/confirm-dialog.dart';
import '../shared/format.dart';
import '../shared/text-link.dart';
import '../theme/look.dart';
import '../theme/type.dart';
import 'speech-model-provider.dart';

Future<bool> offerSpeechModel(BuildContext context, WidgetRef ref, {String? refusal}) async {
  final copy = Copy.of(context);
  final model = ref.read(speechModelProvider);
  final isAccepted = await confirm(
    context,
    Confirmation(
      question: copy.voiceModelQuestion,
      consequence: copy.voiceModelConsequence(
        ref.read(assistantProvider).label,
        formatMegabytes(context, model.missingBytes),
      ),
      action: copy.voiceModelDownload,
      cancel: refusal ?? copy.cancel,
      isHarmless: true,
    ),
  );
  if (isAccepted) unawaited(model.download());
  return isAccepted;
}

final class SpeechModelProgress extends ConsumerWidget {
  const SpeechModelProgress({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final look = Look.of(context);
    final copy = Copy.of(context);
    final model = ref.watch(speechModelProvider);
    final (text, color, action, act) = switch (ref.watch(speechModelStateProvider)) {
      ModelDownloading(:final receivedBytes) => (
        copy.voiceModelProgress(
          formatMegabytes(context, receivedBytes),
          formatMegabytes(context, model.totalBytes),
        ),
        look.inkSoft,
        copy.cancel,
        model.remove,
      ),
      ModelAbsent(hasFailed: true) => (
        copy.voiceModelDownloadFailed,
        look.danger,
        copy.voiceModelRetry,
        model.download,
      ),
      _ => (null, look.inkSoft, '', model.download),
    };
    if (text == null) return const SizedBox.shrink();
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 8,
      children: [
        Text(
          text,
          style: Type.small.copyWith(color: color, fontFeatures: Type.numbers),
        ),
        TextLink(action, onPressed: () => unawaited(act())),
      ],
    );
  }
}
