import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:obelus_core/obelus_core.dart';
import 'package:path/path.dart' as p;

import '../project/project-provider.dart';

final speechModelProvider = Provider<SpeechModel>(
  (ref) => SpeechModel(p.join(ref.watch(shelfProvider).dataFolder, 'speech-model')),
);

final speechModelStateProvider = Provider<SpeechModelState>((ref) {
  final model = ref.watch(speechModelProvider);
  final watching = model.changes.listen((_) => ref.invalidateSelf());
  ref.onDispose(() => unawaited(watching.cancel()));
  return model.state;
});
