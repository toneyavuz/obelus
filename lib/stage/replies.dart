import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../companion/companion.dart';
import '../language/generated/copy.dart';
import '../shared/button.dart';
import '../walk/performer.dart';

final class Replies extends ConsumerWidget {
  const Replies({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final copy = Copy.of(context);
    final companion = ref.read(companionProvider.notifier);
    return Wrap(
      spacing: 8,
      runSpacing: 6,
      children: [
        ObelusButton(
          label: copy.replyNotUnderstood,
          onPressed: () => companion.explainSimpler(copy.replyNotUnderstood),
        ),
        ObelusButton(
          label: copy.replyExample,
          onPressed: () => companion.explainByExample(copy.replyExample),
        ),
        ObelusButton(
          label: copy.replyRepeat,
          onPressed: ref.read(performerProvider.notifier).repeat,
        ),
      ],
    );
  }
}
