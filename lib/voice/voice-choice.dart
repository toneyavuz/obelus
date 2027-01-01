enum VoiceKind { woman, man }

enum VoiceChoice {
  woman1(VoiceKind.woman, 0),
  woman2(VoiceKind.woman, 1),
  woman3(VoiceKind.woman, 2),
  woman4(VoiceKind.woman, 3),
  woman5(VoiceKind.woman, 4),
  man1(VoiceKind.man, 5),
  man2(VoiceKind.man, 6),
  man3(VoiceKind.man, 7),
  man4(VoiceKind.man, 8),
  man5(VoiceKind.man, 9),
  computer(null, null);

  const VoiceChoice(this.kind, this.speaker);

  final VoiceKind? kind;
  final int? speaker;
}
