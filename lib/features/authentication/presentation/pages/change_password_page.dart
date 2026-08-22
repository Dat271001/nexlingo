import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/authentication/domain/validators/password_validator.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/change_password/change_password_bloc.dart';
import 'package:nexlingo/features/authentication/presentation/widgets/auth_primary_button.dart';
import 'package:nexlingo/features/authentication/presentation/widgets/auth_text_field.dart';

final class ChangePasswordPage extends StatefulWidget {
  const ChangePasswordPage({required this.changePasswordBloc, super.key});

  final ChangePasswordBloc changePasswordBloc;

  @override
  State<ChangePasswordPage> createState() => _ChangePasswordPageState();
}

final class _ChangePasswordPageState extends State<ChangePasswordPage> {
  final TextEditingController _oldPasswordController = TextEditingController();
  final TextEditingController _newPasswordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  @override
  void dispose() {
    _oldPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ChangePasswordBloc>.value(
      value: widget.changePasswordBloc,
      child: BlocListener<ChangePasswordBloc, ChangePasswordState>(
        listenWhen: (previous, current) => previous.status != current.status,
        listener: (context, state) {
          if (state.status == ChangePasswordStatus.success) {
            Navigator.of(context).pop(true);
          }
        },
        child: Scaffold(
          appBar: AppBar(title: Text(context.l10n.changePasswordTitle)),
          body: SafeArea(
            child: BlocBuilder<ChangePasswordBloc, ChangePasswordState>(
              builder: (context, state) {
                final l10n = context.l10n;
                final isLoading = state.status == ChangePasswordStatus.loading;
                return ListView(
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  children: <Widget>[
                    Text(
                      l10n.changePasswordTitle,
                      style: Theme.of(context).textTheme.headlineMedium
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: AppSpacing.space2),
                    Text(
                      l10n.changePasswordDescription,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: AppSpacing.space6),
                    AuthTextField(
                      fieldKey: const Key('changePasswordCurrentPasswordField'),
                      controller: _oldPasswordController,
                      label: l10n.currentPasswordLabel,
                      prefixIcon: Icons.lock_outline,
                      obscureText: state.obscureCurrentPassword,
                      autofillHints: const <String>[AutofillHints.password],
                      textInputAction: TextInputAction.next,
                      enabled: !isLoading,
                      errorText: _currentPasswordValidationMessage(
                        context,
                        state,
                      ),
                      onChanged: (_) => _onCredentialEdited(context),
                      suffixIcon: IconButton(
                        key: const Key('toggleChangePasswordCurrentVisibility'),
                        tooltip: state.obscureCurrentPassword
                            ? l10n.showPassword
                            : l10n.hidePassword,
                        onPressed: () => context.read<ChangePasswordBloc>().add(
                          const ChangePasswordCurrentVisibilityToggled(),
                        ),
                        icon: Icon(
                          state.obscureCurrentPassword
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.space4),
                    AuthTextField(
                      fieldKey: const Key('changePasswordNewPasswordField'),
                      controller: _newPasswordController,
                      label: l10n.newPasswordLabel,
                      prefixIcon: Icons.lock_outline,
                      obscureText: state.obscureNewPassword,
                      autofillHints: const <String>[AutofillHints.newPassword],
                      textInputAction: TextInputAction.next,
                      enabled: !isLoading,
                      errorText: _newPasswordValidationMessage(context, state),
                      onChanged: (_) => _onCredentialEdited(context),
                      suffixIcon: IconButton(
                        key: const Key('toggleChangePasswordNewVisibility'),
                        tooltip: state.obscureNewPassword
                            ? l10n.showPassword
                            : l10n.hidePassword,
                        onPressed: () => context.read<ChangePasswordBloc>().add(
                          const ChangePasswordNewVisibilityToggled(),
                        ),
                        icon: Icon(
                          state.obscureNewPassword
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.space4),
                    AuthTextField(
                      fieldKey: const Key('changePasswordConfirmPasswordField'),
                      controller: _confirmPasswordController,
                      label: l10n.confirmNewPasswordLabel,
                      prefixIcon: Icons.lock_outline,
                      obscureText: state.obscureConfirmPassword,
                      autofillHints: const <String>[AutofillHints.newPassword],
                      textInputAction: TextInputAction.done,
                      enabled: !isLoading,
                      onSubmitted: (_) => _submit(context, state),
                      errorText: _confirmPasswordValidationMessage(
                        context,
                        state,
                      ),
                      onChanged: (_) => _onCredentialEdited(context),
                      suffixIcon: IconButton(
                        key: const Key('toggleChangePasswordConfirmVisibility'),
                        tooltip: state.obscureConfirmPassword
                            ? l10n.showPassword
                            : l10n.hidePassword,
                        onPressed: () => context.read<ChangePasswordBloc>().add(
                          const ChangePasswordConfirmVisibilityToggled(),
                        ),
                        icon: Icon(
                          state.obscureConfirmPassword
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                        ),
                      ),
                    ),
                    if (state.status == ChangePasswordStatus.failure)
                      Padding(
                        padding: const EdgeInsets.only(top: AppSpacing.space4),
                        child: Semantics(
                          liveRegion: true,
                          child: Text(
                            l10n.changePasswordFailed,
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.error,
                            ),
                          ),
                        ),
                      ),
                    const SizedBox(height: AppSpacing.space6),
                    AuthPrimaryButton(
                      buttonKey: const Key('changePasswordSubmitButton'),
                      label: l10n.changePasswordButton,
                      isLoading: state.status == ChangePasswordStatus.loading,
                      onPressed: () => _submit(context, state),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  void _submit(BuildContext context, ChangePasswordState state) {
    if (state.status == ChangePasswordStatus.loading) {
      return;
    }
    final bloc = context.read<ChangePasswordBloc>()
      ..add(const ChangePasswordValidationActivated());
    final currentPasswordError = PasswordValidator.validateLoginCredential(
      _oldPasswordController.text,
    );
    final newPasswordError = PasswordValidator.validateNewPassword(
      _newPasswordController.text,
    );
    final confirmPasswordError =
        _confirmPasswordController.text != _newPasswordController.text;
    if (currentPasswordError != null ||
        newPasswordError != null ||
        confirmPasswordError) {
      return;
    }
    bloc.add(
      ChangePasswordSubmitted(
        oldPassword: _oldPasswordController.text,
        newPassword: _newPasswordController.text,
        confirmPassword: _confirmPasswordController.text,
      ),
    );
  }

  String? _currentPasswordValidationMessage(
    BuildContext context,
    ChangePasswordState state,
  ) {
    if (!state.wasSubmitted) {
      return null;
    }
    return switch (PasswordValidator.validateLoginCredential(
      _oldPasswordController.text,
    )) {
      PasswordValidationError.empty => context.l10n.requiredField,
      PasswordValidationError.tooShort ||
      PasswordValidationError.missingLetter ||
      PasswordValidationError.missingNumber => context.l10n.invalidPassword,
      null => null,
    };
  }

  String? _newPasswordValidationMessage(
    BuildContext context,
    ChangePasswordState state,
  ) {
    if (!state.wasSubmitted) {
      return null;
    }
    return switch (PasswordValidator.validateNewPassword(
      _newPasswordController.text,
    )) {
      PasswordValidationError.empty => context.l10n.passwordRequired,
      PasswordValidationError.tooShort ||
      PasswordValidationError.missingLetter ||
      PasswordValidationError.missingNumber => context.l10n.invalidPassword,
      null => null,
    };
  }

  String? _confirmPasswordValidationMessage(
    BuildContext context,
    ChangePasswordState state,
  ) {
    if (!state.wasSubmitted ||
        _confirmPasswordController.text == _newPasswordController.text) {
      return null;
    }
    return context.l10n.passwordMismatch;
  }

  void _onCredentialEdited(BuildContext context) {
    final bloc = context.read<ChangePasswordBloc>();
    final state = bloc.state;
    if (state.status == ChangePasswordStatus.failure || state.failure != null) {
      bloc.add(const ChangePasswordFailureCleared());
    }
    if (state.wasSubmitted) {
      setState(() {});
    }
  }
}
