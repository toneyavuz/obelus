import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:obelus/map/story-lanes.dart';
import 'package:obelus/map/square-layout.dart';
import 'package:obelus/map/wave-layout.dart';
import 'package:obelus_core/obelus_core.dart';

Story story(String title, List<String> paths) => Story(
  title: title,
  example: '',
  stops: [for (final path in paths) Stop(path: path, title: path)],
);

FileEntry file(String path, int lineCount) =>
    FileEntry(path: path, kind: FileKind.text, hash: '', lineCount: lineCount);

void main() {
  group('layoutStories', () {
    test('puts a file that two stories share under itself', () {
      final lanes = layoutStories([
        story('sale', ['gateway', 'price', 'guard', 'store']),
        story('login', ['gateway', 'guard']),
      ], 1200);
      final gateways = lanes.stations.where((station) => station.stop.path == 'gateway').toList();
      final guards = lanes.stations.where((station) => station.stop.path == 'guard').toList();
      expect(gateways.map((station) => station.place.dx).toSet(), hasLength(1));
      expect(guards.map((station) => station.place.dx).toSet(), hasLength(1));
      expect(guards.every((station) => station.isShared), isTrue);
      expect(
        lanes.stations.where((station) => station.stop.path == 'price').single.isShared,
        isFalse,
      );
    });

    test('moves an earlier story along when a later one takes longer to the shared file', () {
      final lanes = layoutStories([
        story('login', ['gateway', 'guard', 'session']),
        story('sale', ['gateway', 'price', 'stock', 'guard']),
      ], 1200);
      final guards = lanes.stations.where((station) => station.stop.path == 'guard');
      expect(guards.map((station) => station.place.dx).toSet(), hasLength(1));
      final [_, guard, session] = lanes.of(0).toList();
      expect(session.place.dx, greaterThan(guard.place.dx));
    });

    test('comes back to a file within one story', () {
      final lanes = layoutStories([
        story('there and back', ['a', 'b', 'a']),
      ], 1200);
      final places = lanes.stations.map((station) => station.place.dx).toList();
      expect(places, [...places]..sort());
      expect(places.toSet(), hasLength(3));
    });

    test('never goes back in a story, even when an earlier one had another order', () {
      final lanes = layoutStories([
        story('there', ['a', 'b', 'c']),
        story('back', ['c', 'b', 'a']),
      ], 1200);
      for (final index in [0, 1]) {
        final places = lanes.of(index).map((station) => station.place.dx).toList();
        expect(places, [...places]..sort());
        expect(places.toSet(), hasLength(3));
      }
    });

    test('finds the station under the pointer', () {
      final lanes = layoutStories([
        story('sale', ['a', 'b']),
      ], 600);
      final second = lanes.stations.last;
      expect(lanes.stationAt(second.place + const Offset(5, 5))?.stop.path, 'b');
      expect(lanes.stationAt(lanes.nameRoomOf(second).center)?.stop.path, 'b');
      expect(lanes.stationAt(second.place + const Offset(60, 0)), isNull);
    });
  });

  group('layoutWave', () {
    const size = Size(1200, 400);

    for (final count in [1, 9, 400, 2500]) {
      test('shows each of $count files once, inside the room it has', () {
        final files = [
          for (var index = 0; index < count; index++) file('apps/a${index % 7}/f$index.ts', index),
        ];
        final wave = layoutWave(partsOf(files), size, headingWidth: (_) => 60);
        expect(wave.marks.map((mark) => mark.file.path).toSet(), hasLength(count));
        expect(wave.bottom, lessThanOrEqualTo(size.height));
        for (final (file: _, :place) in wave.marks) {
          expect(place.left, greaterThanOrEqualTo(0));
          expect(place.right, lessThanOrEqualTo(size.width + 0.01));
        }
      });
    }

    test('writes the name of each file of a folder in full, with more height when it needs it', () {
      final files = [for (var index = 0; index < 300; index++) file('db/f$index.sql', index)];
      final wave = layoutWave(partsOf(files, folder: 'db'), size, headingWidth: (_) => 200);
      expect(wave.headings, hasLength(300));
      expect(wave.headings.every((heading) => heading.place.width == 200), isTrue);
      expect(wave.headings.every((heading) => heading.place.right <= size.width), isTrue);
      expect(wave.bottom, greaterThan(size.height));
      expect(wave.cell.width, lessThan(10));
    });

    test('gives a longer file a taller bar and finds it under the pointer', () {
      final wave = layoutWave(
        partsOf([file('a/short.ts', 3), file('a/long.ts', 900)]),
        size,
        headingWidth: (_) => 20,
      );
      final [short, long] = wave.marks;
      expect(long.place.height, greaterThan(short.place.height));
      expect(wave.markAt(long.place.center)?.file.path, 'a/long.ts');
    });
  });

  group('layoutSquares', () {
    const size = Size(1200, 600);

    for (final count in [1, 9, 400, 2500]) {
      test('shows each of $count files once, in squares that never touch', () {
        final files = [
          for (var index = 0; index < count; index++) file('apps/a${index % 7}/f$index.ts', index),
        ];
        final squares = layoutSquares(partsOf(files), size, headingWidth: (_) => 60);
        expect(squares.marks.map((mark) => mark.file.path).toSet(), hasLength(count));
        expect(squares.marks.map((mark) => mark.place.topLeft).toSet(), hasLength(count));
        for (final (:file, :place) in squares.marks) {
          expect(place.width, closeTo(place.height, 0.001));
          expect(place.left, greaterThanOrEqualTo(0));
          expect(place.right, lessThanOrEqualTo(size.width));
          expect(squares.markAt(place.center)?.file.path, file.path);
        }
      });
    }

    test('puts a folder under the one above it, not into it', () {
      final files = [
        for (var folder = 0; folder < 30; folder++)
          for (var index = 0; index <= folder * 9; index++) file('apps/a$folder/f$index.ts', 1),
      ];
      final squares = layoutSquares(partsOf(files), size, headingWidth: (_) => 80);
      for (final heading in squares.headings) {
        expect(squares.marks.where((mark) => mark.place.overlaps(heading.place)), isEmpty);
      }
    });
  });
}
