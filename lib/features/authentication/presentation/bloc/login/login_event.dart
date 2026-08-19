sealed class LoginEvent {
  const LoginEvent();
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
