import 'package:flutter/foundation.dart';
import 'package:obelus_core/obelus_core.dart';

import '../walk/performer.dart';

enum CompanionProblem { notInstalled, notSignedIn, paidLogin, limitReached, stopped }

@immutable
final class CompanionState {
  const CompanionState({
    this.lines = const [],
    this.isThinking = false,
    this.problem,
    this.message,
    this.until,
  });

  final List<TalkLine> lines;
  final bool isThinking;
  final CompanionProblem? problem;
  final String? message;
  final DateTime? until;

  CompanionState thinking({required bool isThinking}) =>
      CompanionState(lines: lines, isThinking: isThinking);

  CompanionState withLine(TalkLine line) =>
      CompanionState(lines: [...lines, line], isThinking: isThinking);

  CompanionState withRemark(Remark remark) {
    final (:text, :place) = remark;
    final last = lines.lastOrNull;
    if (last == null || last.isReviewer || last.place != place) {
      return withLine(TalkLine(text: text, isReviewer: false, place: place));
    }
    return CompanionState(
      lines: [
        ...lines.take(lines.length - 1),
        TalkLine(text: '${last.text} $text', isReviewer: false, place: place),
      ],
      isThinking: isThinking,
    );
  }

  CompanionState failed(CompanionProblem problem, {String? message, DateTime? until}) =>
      CompanionState(lines: lines, problem: problem, message: message, until: until);
}
