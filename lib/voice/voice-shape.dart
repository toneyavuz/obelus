import 'voice-choice.dart';

const highestLevel = 9;

List<int> _levels(String digits) => digits.split('').map(int.parse).toList(growable: false);

final Map<VoiceChoice, List<int>> voiceShapes = {
  VoiceChoice.woman1: _levels('987576873576421526657515565665'),
  VoiceChoice.woman2: _levels('789767525765313448574415454554'),
  VoiceChoice.woman3: _levels('987885882776431466779718679666'),
  VoiceChoice.woman4: _levels('787685864599645297665176858644'),
  VoiceChoice.woman5: _levels('976557864876431758868534675655'),
  VoiceChoice.man1: _levels('899548626972211427745641646452'),
  VoiceChoice.man2: _levels('896547626972211161876661646542'),
  VoiceChoice.man3: _levels('766666566498763147776745564544'),
  VoiceChoice.man4: _levels('898664665289821446677661666553'),
  VoiceChoice.man5: _levels('976556655863311174776761775655'),
};
