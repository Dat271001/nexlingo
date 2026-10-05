sealed class LoginEvent {
  const LoginEvent();
}

final class LoginFlowResetRequested extends LoginEvent {
  const LoginFlowResetRequested();
}

final class LoginGoogleRequested extends LoginEvent {
  const LoginGoogleRequested();
}

final class LoginOAuthCallbackResumed extends LoginEvent {
  const LoginOAuthCallbackResumed();
}

final class LoginSubmitted extends LoginEvent {
  const LoginSubmitted({required this.email, required this.password});

  final String email;
  final String password;
}

final class LoginValidationActivated extends LoginEvent {
  const LoginValidationActivated();
}

final class LoginFailureCleared extends LoginEvent {
  const LoginFailureCleared();
}

final class LoginPasswordVisibilityToggled extends LoginEvent {
  const LoginPasswordVisibilityToggled();
}
