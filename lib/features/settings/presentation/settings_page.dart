import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/core/localization/locale_cubit.dart';
import 'package:nexlingo/core/localization/locale_state.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/core/responsive/content_constraints.dart';
import 'package:nexlingo/core/theme/theme_cubit.dart';
import 'package:nexlingo/core/theme/theme_state.dart';
import 'package:nexlingo/design_system/foundations/app_metrics.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/shared/notifications/notifications.dart';
import 'package:nexlingo/shared/widgets/nexlingo_app_bar.dart';
import 'package:nexlingo/shared/widgets/nexlingo_surfaces.dart';

final class SettingsPage extends StatelessWidget {
  const SettingsPage({this.onChangePasswordPressed, super.key});

  final Future<bool?> Function()? onChangePasswordPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: nexLingoAppBar(context, title: Text(l10n.settingsTitle)),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: ContentConstraints.formMaxWidth,
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final direction =
                    constraints.maxWidth < 360 ||
                        MediaQuery.textScalerOf(context).scale(14) > 18
                    ? Axis.vertical
                    : Axis.horizontal;
                final optionStyle = SegmentedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.space2,
                    vertical: AppSpacing.space2,
                  ),
                  minimumSize: const Size(0, AppMetrics.touchTarget),
                  side: BorderSide(color: theme.colorScheme.outlineVariant),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.medium),
                  ),
                );
                return ListView(
                  padding: const EdgeInsets.all(AppSpacing.space4),
                  children: <Widget>[
                    _PreferenceCard(
                      icon: Icons.palette_outlined,
                      title: l10n.themeTitle,
                      child: BlocBuilder<ThemeCubit, ThemeState>(
                        builder: (context, state) {
                          return SegmentedButton<ThemeMode>(
                            direction: direction,
                            expandedInsets: direction == Axis.horizontal
                                ? EdgeInsets.zero
                                : null,
                            showSelectedIcon: false,
                            style: optionStyle,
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
                              context.read<ThemeCubit>().setThemeMode(
                                selection.first,
                              );
                            },
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: AppSpacing.space3),
                    _PreferenceCard(
                      icon: Icons.language_rounded,
                      title: l10n.languageTitle,
                      child: BlocBuilder<LocaleCubit, LocaleState>(
                        builder: (context, state) {
                          final selected =
                              state.locale?.languageCode ?? 'system';
                          return SegmentedButton<String>(
                            direction: direction,
                            expandedInsets: direction == Axis.horizontal
                                ? EdgeInsets.zero
                                : null,
                            showSelectedIcon: false,
                            style: optionStyle,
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
                              context.read<LocaleCubit>().setLocale(
                                Locale(value),
                              );
                            },
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: AppSpacing.space3),
                    NexLingoCard(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.space3),
                        child: NexLingoNavigationRow(
                          key: const Key('settingsChangePasswordAction'),
                          compact: true,
                          tonalIcon: true,
                          icon: Icons.lock_outline_rounded,
                          title: l10n.changePasswordAction,
                          onTap: () async {
                            final changed = await onChangePasswordPressed
                                ?.call();
                            if (changed == true && context.mounted) {
                              AppNotification.showSuccess(
                                message: l10n.changePasswordSuccessMessage,
                              );
                            }
                          },
                        ),
                      ),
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
}

final class _PreferenceCard extends StatelessWidget {
  const _PreferenceCard({
    required this.icon,
    required this.title,
    required this.child,
  });

  final IconData icon;
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return NexLingoCard(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.space4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                ExcludeSemantics(
                  child: Container(
                    width: AppSpacing.space10,
                    height: AppSpacing.space10,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(AppRadius.small),
                    ),
                    child: Icon(
                      icon,
                      size: AppMetrics.iconSmall,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.space3),
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(title, style: theme.textTheme.titleSmall),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.space3),
            child,
          ],
        ),
      ),
    );
  }
}
