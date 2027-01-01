import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:obelus/companion/assistant-provider.dart';
import 'package:obelus/companion/companion.dart';
import 'package:obelus/companion/sign-in.dart';
import 'package:obelus/map/caption-writer.dart';
import 'package:obelus/companion/review-tools.dart';
import 'package:obelus/project/project-provider.dart';
import 'package:obelus/reading/reading-provider.dart';
import 'package:obelus/reading/reading.dart';
import 'package:obelus/setting/setting-store.dart';
import 'package:obelus/voice/hearing-state.dart';
import 'package:obelus/voice/hearing.dart';
import 'package:obelus/voice/sound-output.dart';
import 'package:obelus/voice/sound-shape.dart';
import 'package:obelus/voice/speaker.dart';
import 'package:obelus/voice/speaking-voice.dart';
import 'package:obelus/voice/voice-session.dart';
import 'package:obelus/walk/performer.dart';
import 'package:obelus_core/obelus_core.dart';
import 'package:path/path.dart' as p;

import '../../packages/obelus_core/test/support/project_fixture.dart';
import 'fake_conversation.dart';

final class FakeHearing extends Hearing {
  final _phrases = StreamController<List<String>>.broadcast();
  final List<String> told = [];

  @override
  Stream<List<String>> get phrases => _phrases.stream;

  @override
  HearingState build() => const HearingState();

  void say(String phrase) => _phrases.add([phrase]);

  void hearPartly(String partial) => state = state.copyWith(partial: partial);

  void _become(HearingStage stage) {
    told.add(stage.name);
    state = HearingState(stage: stage);
  }

  @override
  Future<void> start(String locale) async => _become(HearingStage.listening);

  @override
  void stop() => _become(HearingStage.off);

  @override
  Future<void> release() async => stop();

  @override
  void pause() {
    if (state.isOn) _become(HearingStage.paused);
  }

  @override
  void overhear() {
    if (state.hears) _become(HearingStage.overhearing);
  }

  @override
  void resume() {
    if (state.stage case HearingStage.paused || HearingStage.overhearing) {
      _become(HearingStage.listening);
    }
  }

  @override
  void expect(List<String> words) {}
}

final class FakeVoice implements SpeakingVoice {
  final List<String> prepared = [];
  final List<String> spoken = [];
  bool isHeld = false;
  bool isMute = false;
  bool isInstant = false;
  Completer<void> making = Completer()..complete();
  Completer<void>? _speaking;

  @override
  Duration position = Duration.zero;

  @override
  Future<SoundShape> prepare(String text, String locale) async {
    prepared.add(text);
    await making.future;
    return const SoundShape(length: Duration(seconds: 2), levels: [0.4, 1, 0.6]);
  }

  @override
  Future<void> cut() => stop();

  @override
  Future<void> say(String text, String locale) {
    if (isMute) throw const FormatException('there is no voice');
    spoken.add(text);
    if (isInstant) return Future.value();
    return (_speaking = Completer<void>()).future;
  }

  void finish() => _speaking?.complete();

  @override
  void hold() => isHeld = true;

  @override
  void goOn() => isHeld = false;

  @override
  Future<void> stop() async {
    if (_speaking?.isCompleted == false) finish();
  }

  @override
  void close() {}
}

final class FakeSigningIn implements SigningIn {
  final _done = Completer<bool>();
  bool isCancelled = false;

  void end({required bool isDone}) => _done.complete(isDone);

  @override
  Future<bool> get isDone => _done.future;

  @override
  void cancel() => isCancelled = true;
}

final class AppFixture {
  AppFixture._(this.projects);

  final ProjectFixture projects;
  final hearing = FakeHearing();
  final voice = FakeVoice();
  final List<FakeConversation> conversations = [];
  final List<String> performed = [];
  final List<bool> screenWishes = [];
  SoundOutput output = (name: 'loudspeaker', isHeadset: false);
  double readingPace = 0;
  Map<Assistant, String> programs = const {Assistant.claude: '/usr/bin/claude'};
  Login login = const PlanLogin('Claude Team');
  final List<({Assistant assistant, ConversationSetup setup})> started = [];
  FakeSigningIn? signingIn;
  Completer<void>? signInOpens;
  final List<String> captionQuestions = [];
  String captionAnswer = '';
  Patience patience = (screen: const Duration(minutes: 5), microphone: const Duration(minutes: 20));
  late ProviderContainer container;

  static Future<AppFixture> start() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final fixture = AppFixture._(await ProjectFixture.start());
    await fixture._open();
    return fixture;
  }

  Reading get reading => container.read(readingProvider);

  Companion get companion => container.read(companionProvider.notifier);

  FakeConversation get companionTalk => conversations.last;

  Desk get desk => container.read(deskProvider).requireValue!;

  String? get openPath => container.read(openPathProvider);

  Future<void> _open() async {
    final file = JsonFile(p.join(projects.shelf.dataFolder, 'settings.json'));
    if (await file.read() == null) await file.write(() => {'language': 'tr'});
    final settings = await SettingStore.open(file);
    container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        settingsProvider.overrideWith(() => settings),
        shelfProvider.overrideWithValue(projects.shelf),
        hearingProvider.overrideWith(() => hearing),
        speakingVoiceProvider.overrideWithValue(voice),
        soundOutputProvider.overrideWithValue(() async => output),
        readingPaceProvider.overrideWith((ref) => readingPace),
        patienceProvider.overrideWith((ref) => patience),
        keepScreenOnProvider.overrideWithValue(({required isOn}) => screenWishes.add(isOn)),
        programsProvider.overrideWith((ref) => programs),
        loginProvider.overrideWith((ref, assistant) => login),
        modelsProvider.overrideWith(
          (ref, assistant) => [
            (id: '${assistant.name}-quick', name: 'Quick'),
            (id: '${assistant.name}-deep', name: 'Deep'),
          ],
        ),
        beginSignInProvider.overrideWithValue((_, _) async {
          await signInOpens?.future;
          return signingIn = FakeSigningIn();
        }),
        captionWriterProvider.overrideWithValue((_, question) async {
          captionQuestions.add(question);
          return captionAnswer;
        }),
        startConversationProvider.overrideWithValue((assistant, setup) async {
          started.add((assistant: assistant, setup: setup));
          conversations.add(FakeConversation());
          return companionTalk;
        }),
      ],
    );
    container.read(toolAccessProvider.notifier).keep((
      address: 'http://tools',
      headers: const {},
      definitions: const [],
    ));
    container
      ..listen(readingProvider, (_, _) {})
      ..listen(companionProvider, (_, _) {})
      ..listen(shownContentProvider, (_, _) {})
      ..listen(performerProvider, (before, now) {
        if (now.remarks.length > (before?.remarks.length ?? 0)) {
          performed.add(now.remarks.last.text);
        }
      });
  }

  Future<String> project(String name, Map<String, String> files) async {
    final id = await projects.project(name, files);
    await container.read(projectOpenerProvider.notifier).open(projects.rootOf(name));
    await container.read(deskProvider.future);
    return id;
  }

  Future<String> use(String tool, [Json input = const {}]) async {
    final answer = await container.read(reviewToolsProvider).desk.answer({
      'jsonrpc': '2.0',
      'id': 1,
      'method': 'tools/call',
      'params': {'name': tool, 'arguments': input},
    });
    final content = (answer!['result']! as Json)['content']! as List<Object?>;
    return (content.single! as Json)['text']! as String;
  }

  Future<void> untilAsked(int count) =>
      until(() => conversations.isNotEmpty && companionTalk.asked.length >= count);

  Future<void> ask(String words) async {
    final count = conversations.isEmpty ? 0 : companionTalk.asked.length;
    companion.say(words);
    await untilAsked(count + 1);
  }

  Future<void> restart() async {
    await container.read(settingsProvider.notifier).finish();
    container.dispose();
    conversations.clear();
    await projects.restart();
    await _open();
    await container.read(deskProvider.future);
  }

  Future<void> end() async {
    await container.read(settingsProvider.notifier).finish();
    container.dispose();
    await projects.end();
  }
}
