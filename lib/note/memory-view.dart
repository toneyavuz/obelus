import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../companion/assistant-provider.dart';
import '../language/generated/copy.dart';
import '../project/project-provider.dart';
import '../shared/confirm-dialog.dart';
import '../stage/remark-text.dart';
import '../theme/code-font.dart';
import '../theme/look.dart';
import '../theme/type.dart';
import 'act.dart';

final class MemoryView extends ConsumerWidget {
  const MemoryView(this.memories, {super.key});

  final List<String> memories;

  Future<void> _forget(BuildContext context, WidgetRef ref, String memory) async {
    final copy = Copy.of(context);
    final isConfirmed = await confirm(
      context,
      Confirmation(
        question: copy.memoryConfirmRemove(ref.read(assistantProvider).label),
        consequence: copy.removeIsFinal,
        action: copy.remove,
        cancel: copy.cancel,
      ),
    );
    if (isConfirmed) await ref.read(deskProvider).value?.forget(memory);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final look = Look.of(context);
    final copy = Copy.of(context);
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 820),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 16,
        children: [
          Text(
            copy.memoryTitle(ref.watch(assistantProvider).label),
            style: Type.heading.copyWith(color: look.ink),
          ),
          for (final memory in memories)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                RemarkText(
                  [(text: memory, place: null)],
                  style: Type.body.copyWith(
                    color: look.ink,
                    fontSize: CodeFont.of(context).textSize,
                    height: 1.6,
                  ),
                ),
                Act(copy.remove, () => unawaited(_forget(context, ref, memory))),
              ],
            ),
        ],
      ),
    );
  }
}
