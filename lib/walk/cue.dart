import 'package:obelus_core/obelus_core.dart';

import 'walk.dart';

sealed class Cue {
  const Cue();

  bool get movesOn => switch (this) {
    Arrive() || ShowMap() => true,
    Speak(:final lines) => lines != null,
    Introduce() => false,
  };
}

final class Arrive extends Cue {
  const Arrive(this.stop, {this.walk});

  final Stop stop;
  final Walk? walk;
}

final class ShowMap extends Cue {
  const ShowMap(this.paths);

  final Set<String> paths;
}

final class Introduce extends Cue {
  const Introduce(this.words);

  final String words;
}

final class Speak extends Cue {
  const Speak(this.text, {this.path, this.lines, this.values = const {}});

  final String text;
  final String? path;
  final LineRange? lines;
  final Map<int, String> values;
}
