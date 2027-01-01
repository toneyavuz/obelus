import '../language/generated/copy.dart';

enum MapViewKind {
  automatic,
  wave,
  squares,
  names;

  String nameIn(Copy copy) => switch (this) {
    automatic => copy.mapViewAutomatic,
    wave => copy.mapViewWave,
    squares => copy.mapViewSquares,
    names => copy.mapViewNames,
  };
}
