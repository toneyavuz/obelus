sealed class Login {
  const Login();
}

final class PlanLogin extends Login {
  const PlanLogin(this.plan);

  final String plan;
}

final class PaidLogin extends Login {
  const PaidLogin();
}

final class NoLogin extends Login {
  const NoLogin();
}
