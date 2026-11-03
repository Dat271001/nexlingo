import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/core/localization/locale_cubit.dart';
import 'package:nexlingo/core/localization/locale_state.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/core/responsive/content_constraints.dart';
import 'package:nexlingo/core/theme/theme_cubit.dart';
import 'package:nexlingo/core/theme/theme_state.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/shared/widgets/nexlingo_app_bar.dart';

enum SettingsPreference { appearance, language }

final class SettingsPreferencePage extends StatelessWidget {
  const SettingsPreferencePage({required this.preference, super.key});

  final SettingsPreference preference;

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
        key: ValueKey('settingsPreference-${preference.name}'),
        backgroundColor: theme.colorScheme.surface,
        appBar: nexLingoAppBar(
          context,
          title: Text(
            preference == SettingsPreference.appearance
                ? l.themeTitle
                : l.languageTitle,
          ),
        ),
        body: SafeArea(
          top: false,
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: ContentConstraints.formMaxWidth,
              ),
              child: switch (preference) {
                SettingsPreference.appearance =>
                  BlocBuilder<ThemeCubit, ThemeState>(
                    builder: (context, state) => _PreferenceChoices<ThemeMode>(
                      selected: state.themeMode,
                      choices: [
                        (ThemeMode.light, l.themeLight),
                        (ThemeMode.dark, l.themeDark),
                        (ThemeMode.system, l.themeSystem),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          context.read<ThemeCubit>().setThemeMode(value);
                        }
                      },
                    ),
                  ),
                SettingsPreference.language =>
                  BlocBuilder<LocaleCubit, LocaleState>(
                    builder: (context, state) => _PreferenceChoices<String>(
                      selected: state.locale?.languageCode ?? 'system',
                      choices: [
                        ('vi', l.languageVietnamese),
                        ('en', l.languageEnglish),
                        ('system', l.languageSystem),
                      ],
                      onChanged: (value) {
                        if (value == null) return;
                        final cubit = context.read<LocaleCubit>();
                        if (value == 'system') {
                          cubit.useSystemLocale();
                        } else {
                          cubit.setLocale(Locale(value));
                        }
                      },
                    ),
                  ),
              },
            ),
          ),
        ),
      ),
    );
  }
}

final class _PreferenceChoices<T> extends StatelessWidget {
  const _PreferenceChoices({
    required this.selected,
    required this.choices,
    required this.onChanged,
  });

  final T selected;
  final List<(T, String)> choices;
  final ValueChanged<T?> onChanged;

  @override
  Widget build(BuildContext context) => RadioGroup<T>(
    groupValue: selected,
    onChanged: onChanged,
    child: ListView(
      padding: const EdgeInsets.all(AppSpacing.space4),
      children: [
        for (final (value, label) in choices)
          RadioListTile<T>(
            key: ValueKey('settingsChoice-$value'),
            value: value,
            title: Text(label),
            selected: value == selected,
            activeColor: Theme.of(context).colorScheme.primary,
            controlAffinity: ListTileControlAffinity.trailing,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.space3,
            ),
          ),
      ],
    ),
  );
}
