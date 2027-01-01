import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:obelus_core/obelus_core.dart';

import '../companion/assistant-provider.dart';
import '../language/generated/copy.dart';
import '../project/project-provider.dart';
import '../shared/confirm-dialog.dart';
import '../stage/place-link.dart';
import '../stage/remark-text.dart';
import '../stage/stage-layout.dart';
import '../theme/code-font.dart';
import '../theme/look.dart';
import '../theme/type.dart';
import '../walk/wayfinder.dart';
import 'act.dart';
import 'memory-view.dart';

final class NotePage extends ConsumerWidget {
  const NotePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final look = Look.of(context);
    final copy = Copy.of(context);
    final notes = ref.watch(notesProvider);
    final memories = ref.watch(memoriesProvider);
    return ListView(
      padding: const EdgeInsetsDirectional.fromSTEB(0, 12, 48, 48),
      children: [
        for (final note in notes) _NoteView(note),
        Padding(
          padding: const EdgeInsetsDirectional.only(start: StageLayout.margin),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 40,
            children: [
              if (notes.isEmpty)
                Text(
                  copy.noteNone(ref.watch(assistantProvider).label),
                  style: Type.body.copyWith(color: look.inkSoft, fontSize: 17, height: 26 / 17),
                )
              else
                _CopyNotes(notes),
              if (memories.isNotEmpty) MemoryView(memories),
            ],
          ),
        ),
      ],
    );
  }
}

final class _NoteView extends ConsumerWidget {
  const _NoteView(this.note);

  final Note note;

  Future<void> _remove(BuildContext context, WidgetRef ref) async {
    final copy = Copy.of(context);
    final isConfirmed = await confirm(
      context,
      Confirmation(
        question: copy.noteConfirmRemove,
        consequence: copy.removeIsFinal,
        action: copy.remove,
        cancel: copy.cancel,
      ),
    );
    if (isConfirmed) await ref.read(deskProvider).value?.removeNote(note.id);
  }

  Future<void> _turnNewCode(BuildContext context, WidgetRef ref) async {
    final copy = Copy.of(context);
    try {
      await ref.read(deskProvider).value?.turnNewCode(note.id);
    } on ObelusFailure {
      if (!context.mounted) return;
      await inform(
        context,
        title: copy.noteNotWritten,
        text: copy.noteCodeChanged,
        close: copy.close,
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final look = Look.of(context);
    final copy = Copy.of(context);
    final Note(:path, :text, :anchor, :newCode) = note;
    return Padding(
      padding: const EdgeInsets.only(bottom: 32),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: StageLayout.margin,
            child: Text(
              '÷',
              textAlign: TextAlign.center,
              style: Type.body.copyWith(color: look.gold, fontSize: 26, height: 28 / 26),
            ),
          ),
          Flexible(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 820),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 8,
                children: [
                  RemarkText(
                    [(text: text, place: (path: path, lines: anchor?.range))],
                    style: Type.body.copyWith(
                      color: look.ink,
                      fontSize: CodeFont.of(context).textSize,
                      height: 1.6,
                    ),
                  ),
                  PlaceLink((path: path, lines: anchor?.range)),
                  if (newCode != null)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: look.band,
                        border: Border(left: BorderSide(color: look.gold, width: 3)),
                      ),
                      child: Text(
                        newCode.after.join('\n'),
                        textDirection: TextDirection.ltr,
                        style: CodeFont.of(context).at(14).copyWith(color: look.ink),
                      ),
                    ),
                  Row(
                    spacing: 4,
                    children: [
                      Act(
                        copy.noteShow,
                        () => unawaited(
                          ref.read(wayfinderProvider).lookAgain((path: path, lines: anchor?.range)),
                        ),
                      ),
                      if (newCode != null)
                        Act(
                          newCode.isApplied ? copy.noteCodeUndo : copy.noteCodeApply,
                          () => unawaited(_turnNewCode(context, ref)),
                        ),
                      Act(copy.remove, () => unawaited(_remove(context, ref))),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

final class _CopyNotes extends StatefulWidget {
  const _CopyNotes(this.notes);

  final List<Note> notes;

  @override
  State<_CopyNotes> createState() => _CopyNotesState();
}

final class _CopyNotesState extends State<_CopyNotes> {
  bool _isCopied = false;

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: describeNotes(widget.notes)));
    if (!mounted) return;
    setState(() => _isCopied = true);
    await Future<void>.delayed(const Duration(seconds: 2));
    if (mounted) setState(() => _isCopied = false);
  }

  @override
  Widget build(BuildContext context) {
    final copy = Copy.of(context);
    return Act(_isCopied ? copy.noteCopied : copy.noteCopyAll, () => unawaited(_copy()));
  }
}
