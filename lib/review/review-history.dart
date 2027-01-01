import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:obelus_core/obelus_core.dart';

import '../project/project-provider.dart';
import '../reading/reading-provider.dart';
import '../walk/walk.dart';

final _reviewsProvider = FutureProvider<List<PastReview>>((ref) async {
  final path = ref.watch(openPathProvider);
  final desk = ref.watch(deskProvider).value;
  ref.watch(standingsProvider);
  return path == null || desk == null ? const [] : desk.reviewsOf(path);
});

// While the reviews of another file are being read, the provider still holds the ones before.
final openReviewsProvider = Provider<List<PastReview>>((ref) {
  final path = ref.watch(openPathProvider);
  final reviews = ref.watch(_reviewsProvider).value ?? const [];
  return reviews.every((review) => review.content.path == path) ? reviews : const [];
});

// The person looks at the file as it was at one of its reviews. When the light falls on a line, the
// file is there as it is now, because that is what the assistant talks about.
final class LookBack extends Notifier<PastReview?> {
  @override
  PastReview? build() {
    ref
      ..watch(currentProjectProvider)
      ..watch(openPathProvider)
      ..listen(companionLightProvider, (_, light) {
        if (light != null) state = null;
      });
    return null;
  }

  void show(PastReview? review) => state = review;
}

final lookBackProvider = NotifierProvider<LookBack, PastReview?>(LookBack.new);
