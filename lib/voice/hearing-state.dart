import 'package:flutter/foundation.dart';

enum HearingStage { off, starting, preparing, loading, listening, overhearing, paused }

enum HearingProblem { blocked, noMicrophone, interrupted, modelFailed }

enum HearingPlace { system, whisper }

@immutable
final class HearingState {
  const HearingState({this.stage = HearingStage.off, this.problem, this.partial = ''});

  final HearingStage stage;
  final HearingProblem? problem;
  final String partial;

  bool get isOn => stage != HearingStage.off;

  bool get hears => stage == HearingStage.listening || stage == HearingStage.overhearing;

  HearingState copyWith({HearingStage? stage, String? partial}) =>
      HearingState(stage: stage ?? this.stage, partial: partial ?? this.partial);
}
