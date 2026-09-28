import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/core/localization/locale_cubit.dart';
import 'package:nexlingo/core/localization/locale_state.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/core/theme/theme_cubit.dart';
import 'package:nexlingo/core/theme/theme_state.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/authentication/domain/use_cases/logout_use_case.dart';
import 'package:nexlingo/features/authentication/presentation/show_logout_confirmation.dart';
import 'package:nexlingo/shared/notifications/notifications.dart';

final class SettingsPage extends StatelessWidget {
  const SettingsPage({
    required this.logoutUseCase,
    this.onChangePasswordPressed,
    super.key,
  });

  final LogoutUseCase logoutUseCase;
  final Future<bool?> Function()? onChangePasswordPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.surface,
        title: Text(l10n.settingsTitle),
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.xl),
          children: <Widget>[
            Text(
              l10n.themeTitle,
              style: Theme.of(context).textTheme.labelSmall,
            ),
            const SizedBox(height: AppSpacing.sm),
            BlocBuilder<ThemeCubit, ThemeState>(
              builder: (context, state) {
                return SegmentedButton<ThemeMode>(
                  direction:
                      MediaQuery.sizeOf(context).width < 360 ||
                          MediaQuery.textScalerOf(context).scale(14) > 18
                      ? Axis.vertical
                      : Axis.horizontal,
                  segments: <ButtonSegment<ThemeMode>>[
                    ButtonSegment<ThemeMode>(
                      value: ThemeMode.system,
                      label: Text(l10n.themeSystem),
                    ),
                    ButtonSegment<ThemeMode>(
                      value: ThemeMode.light,
                      label: Text(l10n.themeLight),
                    ),
                    ButtonSegment<ThemeMode>(
                      value: ThemeMode.dark,
                      label: Text(l10n.themeDark),
                    ),
                  ],
                  selected: <ThemeMode>{state.themeMode},
                  onSelectionChanged: (selection) {
                    context.read<ThemeCubit>().setThemeMode(selection.first);
                  },
                );
              },
            ),
            const SizedBox(height: AppSpacing.xl),
            const Divider(),
            Text(
              l10n.languageTitle,
              style: Theme.of(context).textTheme.labelSmall,
            ),
            const SizedBox(height: AppSpacing.sm),
            BlocBuilder<LocaleCubit, LocaleState>(
              builder: (context, state) {
                final selected = state.locale?.languageCode ?? 'system';
                return SegmentedButton<String>(
                  direction:
                      MediaQuery.sizeOf(context).width < 360 ||
                          MediaQuery.textScalerOf(context).scale(14) > 18
                      ? Axis.vertical
                      : Axis.horizontal,
                  segments: <ButtonSegment<String>>[
                    ButtonSegment<String>(
                      value: 'system',
                      label: Text(l10n.languageSystem),
                    ),
                    ButtonSegment<String>(
                      value: 'en',
                      label: Text(l10n.languageEnglish),
                    ),
                    ButtonSegment<String>(
                      value: 'vi',
                      label: Text(l10n.languageVietnamese),
                    ),
                  ],
                  selected: <String>{selected},
                  onSelectionChanged: (selection) {
                    final value = selection.first;
                    if (value == 'system') {
                      context.read<LocaleCubit>().useSystemLocale();
                      return;
                    }
                    context.read<LocaleCubit>().setLocale(Locale(value));
                  },
                );
              },
            ),
            const SizedBox(height: AppSpacing.xl),
            ListTile(
              key: const Key('settingsChangePasswordAction'),
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.password_outlined),
              title: Text(l10n.changePasswordAction),
              trailing: const Icon(Icons.chevron_right),
              onTap: () async {
                final changed = await onChangePasswordPressed?.call();
                if (changed == true && context.mounted) {
                  AppNotification.showSuccess(
                    message: l10n.changePasswordSuccessMessage,
                  );
                }
              },
            ),
            const Divider(),
            OutlinedButton(
              onPressed: () => showLogoutConfirmation(context),
              child: Text(l10n.logoutButton),
            ),
          ],
        ),
      ),
    );
  }
}
