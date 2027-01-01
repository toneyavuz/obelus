import 'line-change.dart';
import 'project-file.dart';

enum Standing { changed, reviewed, unreviewed }

final class Approval {
  const Approval({required this.hash, required this.at});

  final String hash;
  final DateTime at;
}

final class PastReview {
  const PastReview({required this.at, required this.content, required this.changes});

  final DateTime at;
  final FileContent content;
  final List<LineChange> changes;
}

Standing standingOf(String hash, {required Approval? approval}) => switch (approval) {
  null => Standing.unreviewed,
  Approval(hash: final approved) when approved == hash => Standing.reviewed,
  _ => Standing.changed,
};
