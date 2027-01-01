import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:obelus_core/obelus_core.dart';

import '../project/project-provider.dart';

const _patience = Duration(minutes: 2);

enum TrialStage { running, passed, failed }

@immutable
final class TrialState {
  const TrialState(this.title, this.stage);

  final String title;
  final TrialStage stage;
}

final trialBenchProvider = Provider<TrialBench?>((ref) {
  final root = ref.watch(deskProvider.select((desk) => desk.value?.project.root));
  if (root == null || !TrialBench.isAvailable) return null;
  final bench = TrialBench(root);
  ref.onDispose(bench.stop);
  return bench;
});

final class TrialKeeper extends Notifier<TrialState?> {
  Object? _latest;

  @override
  TrialState? build() {
    ref.watch(currentProjectProvider);
    return null;
  }

  Future<TrialResult> run(
    TrialBench bench, {
    required String title,
    required Map<String, String> files,
    required String command,
  }) async {
    bench.stop();
    final trial = _latest = Object();
    state = TrialState(title, TrialStage.running);
    void end(TrialStage stage) {
      if (ref.mounted && _latest == trial) state = TrialState(title, stage);
    }

    try {
      final result = await bench.run(
        paths: ref.read(filesProvider).map((file) => file.path),
        files: files,
        command: command,
        patience: _patience,
      );
      end(result.exitCode == 0 ? TrialStage.passed : TrialStage.failed);
      return result;
    } on Object {
      end(TrialStage.failed);
      rethrow;
    }
  }

  void clear() {
    _latest = null;
    state = null;
    ref.read(trialBenchProvider)?.stop();
  }
}

final trialProvider = NotifierProvider<TrialKeeper, TrialState?>(TrialKeeper.new);
