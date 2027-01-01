@TestOn('!windows')
library;

import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:obelus/app/program.dart';
import 'package:obelus/voice/hearing-state.dart';
import 'package:obelus/voice/hearing.dart';
import 'package:obelus/voice/microphone.dart';
import 'package:path/path.dart' as p;

import '../../packages/obelus_core/test/support/project_fixture.dart';

final class FakeMicrophone implements Microphone {
  final _losses = StreamController<HearingProblem>.broadcast(sync: true);
  StreamController<Uint8List> _sound = StreamController();
  int openings = 0;
  bool isOpen = false;

  @override
  Stream<HearingProblem> get losses => _losses.stream;

  @override
  Future<Stream<Uint8List>> open() async {
    openings++;
    isOpen = true;
    return (_sound = StreamController()).stream;
  }

  void hear(String sound) => _sound.add(Uint8List.fromList(sound.codeUnits));

  void lose(HearingProblem problem) => _losses.add(problem);

  @override
  Future<void> close() async {
    isOpen = false;
    lose(HearingProblem.interrupted);
  }
}

void main() {
  late Directory folder;
  late FakeMicrophone microphone;
  late ProviderContainer container;

  HearingState state() => container.read(hearingProvider);

  Hearing hearing() => container.read(hearingProvider.notifier);

  String heard() {
    final file = File(p.join(folder.path, 'heard'));
    return file.existsSync() ? String.fromCharCodes(file.readAsBytesSync()) : '';
  }

  setUp(() async {
    folder = await Directory.systemTemp.createTemp('hearing-');
    final program = File(p.join(folder.path, 'listener'));
    await program.writeAsString(
      '#!/bin/sh\necho \'{"type":"ready"}\'\ncat > "${p.join(folder.path, 'heard')}"\n',
    );
    await Process.run('chmod', ['+x', program.path]);
    microphone = FakeMicrophone();
    container = ProviderContainer(
      overrides: [
        microphoneProvider.overrideWithValue(microphone),
        hearingPlaceProvider.overrideWith((ref, locale) => HearingPlace.system),
        programPathProvider.overrideWithValue((name) => program.path),
      ],
    )..listen(hearingProvider, (_, _) {});
    await hearing().start('tr-TR');
    await until(() => state().stage == HearingStage.listening);
  });

  tearDown(() async {
    await hearing().release();
    container.dispose();
    await folder.delete(recursive: true);
  });

  test('passes on what it hears, but not while Claude speaks', () async {
    microphone.hear('first');
    await until(() => heard().contains('first'));
    hearing().pause();
    microphone.hear('claude');
    await pumpEventQueue();
    hearing().resume();
    microphone.hear('second');
    await until(() => heard().contains('second'));
    expect(heard(), isNot(contains('claude')));
  });

  test('says so when the last microphone is gone, and can be started again', () async {
    microphone.lose(HearingProblem.noMicrophone);
    expect((state().stage, state().problem), (HearingStage.off, HearingProblem.noMicrophone));
    await until(() => !microphone.isOpen);
    await hearing().start('tr-TR');
    expect((state().stage, state().problem), (HearingStage.listening, null));
    expect(microphone.openings, 2);
  });

  test('does not take its own stop for a loss', () async {
    hearing().stop();
    await until(() => !microphone.isOpen);
    expect((state().stage, state().problem), (HearingStage.off, null));
  });
}
