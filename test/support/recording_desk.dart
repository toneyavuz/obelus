import 'package:obelus/setting/setting-view.dart';
import 'package:obelus/setting/settings.dart';
import 'package:obelus/voice/voice-choice.dart';

final class RecordingDesk implements SettingDesk {
  Settings? changed;
  final List<VoiceChoice> introduced = [];
  int downloads = 0;
  int removals = 0;
  final List<String> asked = [];

  @override
  void change(Settings settings) => changed = settings;

  @override
  Future<Duration?> introduce(VoiceChoice voice) async {
    introduced.add(voice);
    return const Duration(seconds: 2);
  }

  @override
  void downloadPack() => downloads++;

  @override
  void removePack() => removals++;

  @override
  void signIn() => asked.add('signIn');

  @override
  void cancelSignIn() => asked.add('cancelSignIn');

  @override
  void lookAgain() => asked.add('lookAgain');
}
