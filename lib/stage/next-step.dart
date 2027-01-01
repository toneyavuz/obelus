import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../language/generated/copy.dart';
import '../shared/pressable.dart';
import '../theme/look.dart';
import '../theme/type.dart';
import '../walk/performer.dart';

final class NextStepBar extends ConsumerWidget {
  const NextStepBar(this.next, {super.key});

  static const _width = 72.0;

  final NextStep next;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final look = Look.of(context);
    final copy = Copy.of(context);
    return Pressable(
      onPressed: ref.read(performerProvider.notifier).goOn,
      label: copy.stageNext,
      builder: (context, {required isHovered}) => Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 12,
        children: [
          Container(
            width: _width,
            height: 3,
            alignment: AlignmentDirectional.centerStart,
            color: look.tile,
            child: TweenAnimationBuilder(
              tween: Tween<double>(begin: 0, end: 1),
              duration: next.wait ?? Duration.zero,
              builder: (context, share, _) => FractionallySizedBox(
                widthFactor: share,
                child: ColoredBox(color: look.gold, child: const SizedBox.expand()),
              ),
            ),
          ),
          Text(
            copy.stageNext,
            style: Type.body.copyWith(color: isHovered ? look.ink : look.inkSoft),
          ),
        ],
      ),
    );
  }
}
