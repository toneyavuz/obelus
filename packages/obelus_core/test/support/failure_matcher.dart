import 'package:obelus_core/obelus_core.dart';
import 'package:test/test.dart';

Matcher failsWith(FailureCode code) =>
    throwsA(isA<ObelusFailure>().having((failure) => failure.code, 'code', code));
