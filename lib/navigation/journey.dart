import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:obelus_core/obelus_core.dart';

import '../code/code-view.dart';
import '../project/project-provider.dart';
import '../reading/reading-provider.dart';
import '../review/review-provider.dart';
import '../walk/walk.dart';

const _mostSpots = 100;

@immutable
final class _Spot {
  const _Spot({required this.room, required this.place, required this.standing, this.topLine});

  final RoomState room;
  final ReadingPlace place;
  final Standing? standing;
  final int? topLine;

  bool isSameAs(_Spot other) =>
      room.room == other.room.room &&
      switch (room.room) {
        Room.code => place.path == other.place.path,
        Room.map => room.folder == other.room.folder && standing == other.standing,
        Room.notes || Room.talk => true,
      };
}

typedef JourneyState = ({bool canGoBack, bool canGoForward});

final class Journey extends Notifier<JourneyState> {
  final List<_Spot> _past = [];
  final List<_Spot> _future = [];
  late _Spot _here;
  bool _isTravelling = false;

  @override
  JourneyState build() {
    ref
      ..watch(currentProjectProvider)
      ..listen(roomProvider, (_, _) => _notice())
      ..listen(placeProvider, (_, _) => _notice())
      ..listen(shownStandingProvider, (_, _) => _notice());
    _past.clear();
    _future.clear();
    _here = _look();
    return (canGoBack: false, canGoForward: false);
  }

  void goBack() => _travel(_past, _future);

  void goForward() => _travel(_future, _past);

  void _notice() {
    if (_isTravelling) return;
    final now = _look();
    if (!now.isSameAs(_here)) {
      _past.add(_leaving());
      if (_past.length > _mostSpots) _past.removeAt(0);
      _future.clear();
    }
    _here = now;
    _tell();
  }

  void _travel(List<_Spot> from, List<_Spot> to) {
    if (from.isEmpty) return;
    to.add(_leaving());
    final spot = _here = from.removeLast();
    _isTravelling = true;
    ref.read(shownStandingProvider.notifier).show(spot.standing);
    ref.read(placeProvider.notifier).returnTo(spot.place, topLine: spot.topLine);
    ref.read(roomProvider.notifier).returnTo(spot.room);
    _isTravelling = false;
    _tell();
  }

  _Spot _look() => _Spot(
    room: ref.read(roomProvider),
    place: ref.read(placeProvider),
    standing: ref.read(shownStandingProvider),
  );

  _Spot _leaving() => _Spot(
    room: _here.room,
    place: _here.place,
    standing: _here.standing,
    topLine: _here.room.room == Room.code ? ref.read(codeViewProvider).lines?.startLine : null,
  );

  void _tell() => state = (canGoBack: _past.isNotEmpty, canGoForward: _future.isNotEmpty);
}

final journeyProvider = NotifierProvider<Journey, JourneyState>(Journey.new);
