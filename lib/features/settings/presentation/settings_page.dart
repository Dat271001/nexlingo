import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/core/localization/locale_cubit.dart';
import 'package:nexlingo/core/localization/locale_state.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/core/navigation/app_external_links.dart';
import 'package:nexlingo/core/responsive/content_constraints.dart';
import 'package:nexlingo/core/theme/theme_cubit.dart';
import 'package:nexlingo/core/theme/theme_state.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/shared/widgets/nexlingo_app_bar.dart';
import 'package:nexlingo/shared/widgets/nexlingo_surfaces.dart';

import 'widgets/settings_account_content.dart';
import 'widgets/settings_section.dart';

final class SettingsPage extends StatelessWidget {
  const SettingsPage({
    this.onChangePasswordPressed,
    this.openExternalLink = openAppExternalLink,
    super.key,
  });

  final Future<bool> Function(Uri) openExternalLink;
  final Future<bool?> Function()? onChangePasswordPressed;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    return Theme(
      data: theme.copyWith(
        splashFactory: NoSplash.splashFactory,
        splashColor: Colors.transparent,
        highlightColor: Colors.transparent,
      ),
      child: Scaffold(
        backgroundColor: theme.colorScheme.surface,
        appBar: nexLingoAppBar(context, title: Text(l.settingsTitle)),
        body: SafeArea(
          top: false,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: ContentConstraints.formMaxWidth,
              ),
              child: ListView(
                padding: const EdgeInsets.all(AppSpacing.space4),
                children: [
                  SettingsAccountContent(
                    openExternalLink: openExternalLink,
                    onChangePasswordPressed: onChangePasswordPressed,
                    preferences: SettingsSection(
                      key: const Key('settingsSystemSection'),
                      title: l.settingsSystemSection,
                      children: [
                        BlocBuilder<ThemeCubit, ThemeState>(
                          builder: (context, state) => NexLingoNavigationRow(
                            key: const Key('settingsAppearance'),
                            compact: true,
                            icon: Icons.palette_outlined,
                            iconColor: theme.colorScheme.primary,
                            title: l.themeTitle,
                            subtitle: switch (state.themeMode) {
                              ThemeMode.system => l.themeSystem,
                              ThemeMode.light => l.themeLight,
                              ThemeMode.dark => l.themeDark,
                            },
                            onTap: () =>
                                context.push(AppRoutes.settingsAppearance),
                          ),
                        ),
                        BlocBuilder<LocaleCubit, LocaleState>(
                          builder: (context, state) => NexLingoNavigationRow(
                            key: const Key('settingsLanguage'),
                            compact: true,
                            icon: Icons.language_outlined,
                            iconColor: theme.colorScheme.primary,
                            title: l.languageTitle,
                            subtitle: switch (state.locale?.languageCode) {
                              'en' => l.languageEnglish,
                              'vi' => l.languageVietnamese,
                              _ => l.languageSystem,
                            },
                            onTap: () =>
                                context.push(AppRoutes.settingsLanguage),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
