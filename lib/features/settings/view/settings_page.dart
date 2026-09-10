import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/widgets/app_color_scheme_preview.dart';
import '../../../app/widgets/app_segmented_choice.dart';
import '../../../app/widgets/app_select.dart';
import '../cubit/settings_cubit.dart';
import '../models/app_color_scheme.dart';
import '../models/app_locale.dart';
import '../models/app_theme_mode.dart';

final class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Scaffold(
        appBar: AppBar(title: Text(text.appTitle)),
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) => Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: constraints.maxWidth > 640 ? 600 : double.infinity,
                ),
                child: ListView(
                  padding: const EdgeInsets.all(24),
                  children: [
                    Text(
                      text.welcomeTitle,
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      text.welcomeDescription,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    const SizedBox(height: 32),
                    Text(
                      text.appearance,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 12),
                    const _ThemeModeSelector(),
                    const SizedBox(height: 24),
                    const _ColorSchemeSelector(),
                    const SizedBox(height: 24),
                    const _LocaleSelector(),
                    const SizedBox(height: 16),
                    const _SettingsFeedback(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

final class _ColorSchemeSelector extends StatelessWidget {
  const _ColorSchemeSelector();

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    return BlocBuilder<SettingsCubit, SettingsState>(
      buildWhen: (previous, current) =>
          previous.colorScheme != current.colorScheme,
      builder: (context, state) => AppSelect<AppColorScheme>(
        label: text.colorScheme,
        value: state.colorScheme,
        options: [
          AppSelectOption(
            value: AppColorScheme.paper,
            label: text.paperScheme,
            leading: const AppColorSchemePreview(
              colorScheme: AppColorScheme.paper,
            ),
          ),
          AppSelectOption(
            value: AppColorScheme.sand,
            label: text.sandScheme,
            leading: const AppColorSchemePreview(
              colorScheme: AppColorScheme.sand,
            ),
          ),
          AppSelectOption(
            value: AppColorScheme.mist,
            label: text.mistScheme,
            leading: const AppColorSchemePreview(
              colorScheme: AppColorScheme.mist,
            ),
          ),
          AppSelectOption(
            value: AppColorScheme.sage,
            label: text.sageScheme,
            leading: const AppColorSchemePreview(
              colorScheme: AppColorScheme.sage,
            ),
          ),
          AppSelectOption(
            value: AppColorScheme.lavender,
            label: text.lavenderScheme,
            leading: const AppColorSchemePreview(
              colorScheme: AppColorScheme.lavender,
            ),
          ),
          AppSelectOption(
            value: AppColorScheme.rose,
            label: text.roseScheme,
            leading: const AppColorSchemePreview(
              colorScheme: AppColorScheme.rose,
            ),
          ),
          AppSelectOption(
            value: AppColorScheme.porcelain,
            label: text.porcelainScheme,
            leading: const AppColorSchemePreview(
              colorScheme: AppColorScheme.porcelain,
            ),
          ),
          AppSelectOption(
            value: AppColorScheme.midnight,
            label: text.midnightScheme,
            leading: const AppColorSchemePreview(
              colorScheme: AppColorScheme.midnight,
            ),
          ),
          AppSelectOption(
            value: AppColorScheme.charcoal,
            label: text.charcoalScheme,
            leading: const AppColorSchemePreview(
              colorScheme: AppColorScheme.charcoal,
            ),
          ),
          AppSelectOption(
            value: AppColorScheme.obsidian,
            label: text.obsidianScheme,
            leading: const AppColorSchemePreview(
              colorScheme: AppColorScheme.obsidian,
            ),
          ),
        ],
        onChanged: context.read<SettingsCubit>().selectColorScheme,
      ),
    );
  }
}

final class _ThemeModeSelector extends StatelessWidget {
  const _ThemeModeSelector();

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    return BlocBuilder<SettingsCubit, SettingsState>(
      buildWhen: (previous, current) => previous.themeMode != current.themeMode,
      builder: (context, state) => AppSegmentedChoice<AppThemeMode>(
        value: state.themeMode,
        options: [
          AppSegmentedOption(
            value: AppThemeMode.system,
            label: text.systemTheme,
          ),
          AppSegmentedOption(value: AppThemeMode.light, label: text.lightTheme),
          AppSegmentedOption(value: AppThemeMode.dark, label: text.darkTheme),
        ],
        onChanged: context.read<SettingsCubit>().selectThemeMode,
      ),
    );
  }
}

final class _LocaleSelector extends StatelessWidget {
  const _LocaleSelector();

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    return BlocBuilder<SettingsCubit, SettingsState>(
      buildWhen: (previous, current) => previous.locale != current.locale,
      builder: (context, state) => AppSelect<AppLocale>(
        label: text.language,
        value: state.locale,
        options: [
          AppSelectOption(value: AppLocale.fa, label: text.persian),
          AppSelectOption(value: AppLocale.en, label: text.english),
        ],
        onChanged: context.read<SettingsCubit>().selectLocale,
      ),
    );
  }
}

final class _SettingsFeedback extends StatelessWidget {
  const _SettingsFeedback();

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    return BlocBuilder<SettingsCubit, SettingsState>(
      buildWhen: (previous, current) => previous.status != current.status,
      builder: (context, state) => switch (state.status) {
        SettingsStatus.error => Text(
          text.settingsError,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Theme.of(context).colorScheme.error,
          ),
        ),
        SettingsStatus.success => Text(
          text.settingsSaved,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        _ => const SizedBox.shrink(),
      },
    );
  }
}
