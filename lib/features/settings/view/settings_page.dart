import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../../app/l10n/app_localizations.dart';
import '../cubit/settings_cubit.dart';
import '../models/app_color_scheme.dart';
import '../models/app_locale.dart';
import '../models/app_theme_mode.dart';

final class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: UiTheme.of(context).colors.cream0,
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
                  Row(
                    children: [
                      UiIconButton(
                        icon: Directionality.of(context) == TextDirection.rtl
                            ? UiIconKind.right
                            : UiIconKind.left,
                        tooltip: MaterialLocalizations.of(
                          context,
                        ).backButtonTooltip,
                        onPressed: () => Navigator.of(context).maybePop(),
                      ),
                      const SizedBox(width: 12),
                      UiText.h2(text.appTitle),
                    ],
                  ),
                  const SizedBox(height: 28),
                  UiText.h1(text.welcomeTitle),
                  const SizedBox(height: 12),
                  UiText.body(text.welcomeDescription),
                  const SizedBox(height: 32),
                  UiText.h3(text.appearance),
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
      builder: (context, state) => UiSelect(
        label: text.colorScheme,
        value: state.colorScheme.name,
        options: [
          UiSelectOption(
            value: AppColorScheme.paper.name,
            label: text.paperScheme,
          ),
          UiSelectOption(
            value: AppColorScheme.sand.name,
            label: text.sandScheme,
          ),
          UiSelectOption(
            value: AppColorScheme.mist.name,
            label: text.mistScheme,
          ),
          UiSelectOption(
            value: AppColorScheme.sage.name,
            label: text.sageScheme,
          ),
          UiSelectOption(
            value: AppColorScheme.lavender.name,
            label: text.lavenderScheme,
          ),
          UiSelectOption(
            value: AppColorScheme.rose.name,
            label: text.roseScheme,
          ),
          UiSelectOption(
            value: AppColorScheme.porcelain.name,
            label: text.porcelainScheme,
          ),
          UiSelectOption(
            value: AppColorScheme.midnight.name,
            label: text.midnightScheme,
          ),
          UiSelectOption(
            value: AppColorScheme.charcoal.name,
            label: text.charcoalScheme,
          ),
          UiSelectOption(
            value: AppColorScheme.obsidian.name,
            label: text.obsidianScheme,
          ),
        ],
        onChanged: (value) => context.read<SettingsCubit>().selectColorScheme(
          AppColorScheme.values.byName(value),
        ),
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
      builder: (context, state) => UiSegmentedChoice(
        value: state.themeMode.name,
        options: [
          UiSegmentedChoiceOption(
            value: AppThemeMode.system.name,
            label: text.systemTheme,
          ),
          UiSegmentedChoiceOption(
            value: AppThemeMode.light.name,
            label: text.lightTheme,
          ),
          UiSegmentedChoiceOption(
            value: AppThemeMode.dark.name,
            label: text.darkTheme,
          ),
        ],
        onChanged: (value) => context.read<SettingsCubit>().selectThemeMode(
          AppThemeMode.values.byName(value),
        ),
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
      builder: (context, state) => UiSelect(
        label: text.language,
        value: state.locale.name,
        options: [
          UiSelectOption(value: AppLocale.fa.name, label: text.persian),
          UiSelectOption(value: AppLocale.en.name, label: text.english),
        ],
        onChanged: (value) => context.read<SettingsCubit>().selectLocale(
          AppLocale.values.byName(value),
        ),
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
      builder: (context, state) => AnimatedSwitcher(
        duration: const Duration(milliseconds: 260),
        reverseDuration: const Duration(milliseconds: 180),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: (child, animation) => FadeTransition(
          opacity: animation,
          child: SizeTransition(sizeFactor: animation, child: child),
        ),
        child: switch (state.status) {
          SettingsStatus.error => UiInlineMessage(
            key: const ValueKey('settings-error'),
            title: text.settingsError,
            tone: UiFeedbackTone.danger,
          ),
          SettingsStatus.success => UiInlineMessage(
            key: const ValueKey('settings-success'),
            title: text.settingsSaved,
            tone: UiFeedbackTone.success,
          ),
          _ => const SizedBox.shrink(key: ValueKey('settings-hidden')),
        },
      ),
    );
  }
}
