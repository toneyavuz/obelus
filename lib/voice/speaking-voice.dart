import 'sound-shape.dart';

abstract interface class SpeakingVoice {
  Duration get position;

  Future<SoundShape> prepare(String text, String locale);

  Future<void> say(String text, String locale);

  void hold();

  void goOn();

  Future<void> cut();

  Future<void> stop();

  void close();
}
