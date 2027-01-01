import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:obelus_core/obelus_core.dart';

import 'assistant-provider.dart';
import 'companion.dart';

enum SignInStage { idle, waiting, failed }

typedef BeginSignIn = Future<SigningIn> Function(Assistant assistant, String program);

final beginSignInProvider = Provider<BeginSignIn>(
  (ref) =>
      (assistant, program) => beginSignIn(assistant.program, program),
);

final class SignIn extends Notifier<SignInStage> {
  SigningIn? _running;
  Object? _latest;

  @override
  SignInStage build() {
    ref
      ..watch(assistantProvider)
      ..onDispose(_stop);
    return SignInStage.idle;
  }

  Future<void> begin() async {
    if (state == SignInStage.waiting) return;
    final assistant = ref.read(assistantProvider);
    final program = ref.read(programsProvider).value?[assistant];
    if (program == null) return;
    state = SignInStage.waiting;
    final attempt = _latest = Object();
    bool isGivenUp() => !ref.mounted || _latest != attempt;
    final isDone = await _waitForPerson(assistant, program, isGivenUp: isGivenUp);
    if (isGivenUp()) return;
    state = isDone ? SignInStage.idle : SignInStage.failed;
    if (!isDone) return;
    ref
      ..invalidate(loginProvider(assistant))
      ..invalidate(modelsProvider(assistant));
    ref.read(companionProvider.notifier).startOver();
  }

  Future<bool> _waitForPerson(
    Assistant assistant,
    String program, {
    required bool Function() isGivenUp,
  }) async {
    try {
      final running = await ref.read(beginSignInProvider)(assistant, program);
      if (isGivenUp()) {
        running.cancel();
        return false;
      }
      _running = running;
      return await running.isDone;
    } on Exception {
      return false;
    }
  }

  void cancel() {
    _stop();
    state = SignInStage.idle;
  }

  void _stop() {
    _running?.cancel();
    _running = null;
    _latest = null;
  }
}

final signInProvider = NotifierProvider<SignIn, SignInStage>(SignIn.new);
