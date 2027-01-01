import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:obelus/companion/assistant-provider.dart';
import 'package:obelus/companion/companion-state.dart';
import 'package:obelus/companion/companion.dart';
import 'package:obelus/companion/sign-in.dart';
import 'package:obelus/setting/setting-store.dart';
import 'package:obelus_core/obelus_core.dart';

import '../../packages/obelus_core/test/support/project_fixture.dart';
import '../support/app_fixture.dart';

void main() {
  late AppFixture app;

  SignInStage stage() => app.container.read(signInProvider);

  SignIn signIn() => app.container.read(signInProvider.notifier);

  setUp(() async {
    app = await AppFixture.start();
    await app.project('shop', const {'src/main.ts': 'open();\n'});
    app.container.listen(signInProvider, (_, _) {});
    await app.container.read(programsProvider.future);
  });

  tearDown(() => app.end());

  test('talks with the new account after the person came through', () async {
    app.login = const NoLogin();
    app.companion.say('merhaba');
    await until(
      () => app.container.read(companionProvider).problem == CompanionProblem.notSignedIn,
    );

    unawaited(signIn().begin());
    await until(() => app.signingIn != null);
    expect(stage(), SignInStage.waiting);
    app
      ..login = const PlanLogin('Claude Max')
      ..signingIn!.end(isDone: true);
    await until(() => stage() == SignInStage.idle);
    expect(app.container.read(companionProvider).problem, isNull);
    final login = await app.container.read(loginProvider(Assistant.claude).future);
    expect((login! as PlanLogin).plan, 'Claude Max');
  });

  test('can be given up before the program has even started', () async {
    app.signInOpens = Completer();
    unawaited(signIn().begin());
    expect(stage(), SignInStage.waiting);
    signIn().cancel();
    app.signInOpens!.complete();
    await until(() => app.signingIn?.isCancelled ?? false);
    expect(stage(), SignInStage.idle);
  });

  test('says so when the program cannot start', () async {
    app.signInOpens = Completer()..completeError(const FormatException('no such program'));
    await signIn().begin();
    expect(stage(), SignInStage.failed);
  });

  test('leaves the talk alone when the person gives up or turns to another one', () async {
    await app.ask('merhaba');
    unawaited(signIn().begin());
    await until(() => app.signingIn != null);
    signIn().cancel();
    expect((stage(), app.signingIn!.isCancelled), (SignInStage.idle, true));

    final given = app.signingIn;
    unawaited(signIn().begin());
    await until(() => app.signingIn != given);
    app.signingIn!.end(isDone: false);
    await until(() => stage() == SignInStage.failed);
    expect(app.companionTalk.isClosed, isFalse);

    app.container
        .read(settingsProvider.notifier)
        .change((settings) => settings.copyWith(assistant: Assistant.codex));
    expect(stage(), SignInStage.idle);
  });
}
