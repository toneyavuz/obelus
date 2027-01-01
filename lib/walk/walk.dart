import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:obelus_core/obelus_core.dart';

import '../project/project-provider.dart';
import '../reading/reading-provider.dart';

@immutable
final class Walk {
  const Walk(this.story, {this.index = 0});

  final Story story;
  final int index;

  Stop get stop => story.stops[index];

  Walk at(int index) => Walk(story, index: index);
}

final class WalkKeeper extends Notifier<Walk?> {
  @override
  Walk? build() {
    ref.watch(currentProjectProvider);
    return null;
  }

  void begin(Walk walk) => state = walk;
}

final walkProvider = NotifierProvider<WalkKeeper, Walk?>(WalkKeeper.new);

final class CompanionLight extends Notifier<LineRange?> {
  @override
  LineRange? build() {
    ref.watch(openPathProvider);
    return null;
  }

  @override
  bool updateShouldNotify(LineRange? previous, LineRange? next) => true;

  void shineOn(LineRange lines) => state = lines;
}

final companionLightProvider = NotifierProvider<CompanionLight, LineRange?>(CompanionLight.new);

final class ExampleValues extends Notifier<Map<int, String>> {
  @override
  Map<int, String> build() {
    ref.watch(openPathProvider);
    return const {};
  }

  void write(Map<int, String> values) => state = {...state, ...values};
}

final exampleValuesProvider = NotifierProvider<ExampleValues, Map<int, String>>(ExampleValues.new);

enum Room { code, map, notes, talk }

typedef Scene = ({Room room, String? folder});

@immutable
final class RoomState {
  const RoomState(this.room, {this.trail = const [], this.pointedPaths = const {}});

  final Room room;
  final List<String> trail;
  final Set<String> pointedPaths;

  String? get folder => trail.lastOrNull;

  Scene get scene => (room: room, folder: room == Room.map ? folder : null);
}

final class RoomKeeper extends Notifier<RoomState> {
  @override
  RoomState build() {
    ref.watch(currentProjectProvider);
    return const RoomState(Room.map);
  }

  void enter(Room room) {
    final leavesFolder = switch (room) {
      Room.map => state.room == Room.map,
      Room.code => _isReadingElsewhere,
      Room.notes || Room.talk => false,
    };
    state = RoomState(room, trail: leavesFolder ? const [] : state.trail);
  }

  void openFolder(String folder) => state = RoomState(
    Room.map,
    trail: [...state.trail.where((step) => folder.startsWith('$step/')), folder],
  );

  void showFolder(List<String> trail) => state = RoomState(Room.map, trail: trail);

  void returnTo(RoomState room) => state = room;

  void pointAt(Set<String> paths) {
    final folder = state.folder;
    final staysInFolder =
        folder != null && paths.isNotEmpty && paths.every((path) => isInFolder(path, folder));
    state = RoomState(Room.map, trail: staysInFolder ? state.trail : const [], pointedPaths: paths);
  }

  bool get _isReadingElsewhere {
    final (path, folder) = (ref.read(openPathProvider), state.folder);
    return path != null && folder != null && !isInFolder(path, folder);
  }
}

final roomProvider = NotifierProvider<RoomKeeper, RoomState>(RoomKeeper.new);
