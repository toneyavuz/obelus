import 'package:flutter/widgets.dart';
import 'package:obelus_core/obelus_core.dart';

import '../language/generated/copy.dart';
import '../theme/look.dart';

Color colorOfStanding(Look look, Standing standing) => switch (standing) {
  Standing.changed => look.changed,
  Standing.reviewed => look.reviewed,
  Standing.unreviewed => look.tile,
};

String nameOfStanding(Copy copy, Standing standing) => switch (standing) {
  Standing.changed => copy.standingChanged,
  Standing.reviewed => copy.standingReviewed,
  Standing.unreviewed => copy.standingUnreviewed,
};
