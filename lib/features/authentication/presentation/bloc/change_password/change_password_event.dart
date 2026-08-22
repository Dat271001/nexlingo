sealed class ChangePasswordEvent {
  const ChangePasswordEvent();
}

final class ChangePasswordValidationActivated extends ChangePasswordEvent {
  const ChangePasswordValidationActivated();
}

final class ChangePasswordFailureCleared extends ChangePasswordEvent {
  const ChangePasswordFailureCleared();
}

final class ChangePasswordSubmitted extends ChangePasswordEvent {
  const ChangePasswordSubmitted({
    required this.oldPassword,
    required this.newPassword,
    required this.confirmPassword,
  });

  final String oldPassword;
  final String newPassword;
  final String confirmPassword;
}

final class ChangePasswordCurrentVisibilityToggled extends ChangePasswordEvent {
  const ChangePasswordCurrentVisibilityToggled();
}

final class ChangePasswordNewVisibilityToggled extends ChangePasswordEvent {
  const ChangePasswordNewVisibilityToggled();
}

final class ChangePasswordConfirmVisibilityToggled extends ChangePasswordEvent {
  const ChangePasswordConfirmVisibilityToggled();
}
