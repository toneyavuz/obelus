import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart' show Tooltip;
import 'package:obelus_core/obelus_core.dart' show Stop;

import '../companion/companion.dart';
import '../navigation/crumb-line.dart';
import '../navigation/journey-buttons.dart';
import '../project/project-menu.dart';
import '../review/approval-button.dart';
import '../shared/platform.dart';
import '../shared/pressable.dart';
import '../theme/type.dart';
import '../walk/performer.dart';
import '../walk/walk.dart';
import '../theme/look.dart';
import 'stage-layout.dart';

const _windowButtons = 72.0;
const _projectWidth = 260.0;

final class TopLine extends ConsumerWidget {
  const TopLine({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final room = ref.watch(roomProvider.select((state) => state.room));
    final walk = ref.watch(walkProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: StageLayout.topLine,
          child: Padding(
            padding: EdgeInsets.only(left: isMac ? _windowButtons : 12, right: 24),
            child: Row(
              children: [
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: _projectWidth),
                  child: const ProjectMenu(),
                ),
                const SizedBox(width: 16),
                const JourneyButtons(),
                const SizedBox(width: 6),
                const Expanded(child: CrumbLine()),
                const SizedBox(width: 24),
                if (room == Room.code) const ApprovalButton(),
              ],
            ),
          ),
        ),
        if (walk != null)
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(StageLayout.margin - 8, 0, 24, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _WalkLine(walk),
                Padding(
                  padding: const EdgeInsetsDirectional.only(start: 8),
                  child: Text(
                    walk.story.example,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Type.small.copyWith(color: Look.of(context).goldInk),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

final class _WalkLine extends ConsumerWidget {
  const _WalkLine(this.walk);

  final Walk walk;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final look = Look.of(context);
    return LayoutBuilder(
      builder: (context, constraints) => Row(
        children: [
          for (final (index, stop) in walk.story.stops.indexed) ...[
            if (index > 0)
              Expanded(
                child: Container(
                  height: 2,
                  constraints: const BoxConstraints(minWidth: 10),
                  color: index <= walk.index ? look.gold : look.tile,
                ),
              ),
            _StopMark(
              stop: stop,
              isPassed: index < walk.index,
              isHere: index == walk.index,
              onPressed: () async {
                final companion = ref.read(companionProvider.notifier);
                ref.read(walkProvider.notifier).begin(walk.at(index));
                await ref.read(performerProvider.notifier).visit(stop.place);
                companion.goToStop(stop.title);
              },
            ),
          ],
          const Expanded(child: SizedBox.shrink()),
        ],
      ),
    );
  }
}

final class _StopMark extends StatelessWidget {
  const _StopMark({
    required this.stop,
    required this.isPassed,
    required this.isHere,
    required this.onPressed,
  });

  final Stop stop;
  final bool isPassed;
  final bool isHere;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    return Tooltip(
      message: '${stop.title}\n${stop.path}',
      child: Pressable(
        onPressed: onPressed,
        label: stop.title,
        isSelected: isHere,
        builder: (context, {required isHovered}) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 8,
            children: [
              Container(
                width: isHere ? 14 : 11,
                height: isHere ? 14 : 11,
                decoration: BoxDecoration(
                  color: isPassed || isHere ? look.gold : look.room,
                  border: Border.all(
                    color: isPassed || isHere ? look.gold : look.inkFaint,
                    width: 2,
                  ),
                  shape: BoxShape.circle,
                ),
              ),
              if (isHere || isHovered)
                Text(
                  stop.title,
                  style: Type.body.copyWith(color: look.ink, fontWeight: Type.medium),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
