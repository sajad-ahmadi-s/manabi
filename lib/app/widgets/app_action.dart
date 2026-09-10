import 'package:flutter/material.dart';

import 'app_pressable.dart';

enum AppActionVariant { primary, secondary, quiet, danger }

final class AppAction extends StatelessWidget {
  const AppAction({
    required this.label,
    required this.onPressed,
    super.key,
    this.variant = AppActionVariant.primary,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppActionVariant variant;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final style = switch (variant) {
      AppActionVariant.primary => (
        colors.primary,
        colors.onPrimary,
        colors.primary,
      ),
      AppActionVariant.secondary => (
        colors.surface,
        colors.onSurface,
        colors.outlineVariant,
      ),
      AppActionVariant.quiet => (
        Colors.transparent,
        colors.onSurfaceVariant,
        Colors.transparent,
      ),
      AppActionVariant.danger => (
        colors.surface,
        colors.error,
        colors.errorContainer,
      ),
    };
    return Opacity(
      opacity: onPressed == null ? .4 : 1,
      child: AppPressable(
        onTap: onPressed,
        semanticLabel: label,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: style.$1,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: style.$3),
            boxShadow: variant == AppActionVariant.primary
                ? [
                    BoxShadow(
                      color: colors.primary.withValues(alpha: .24),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ]
                : null,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 11),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: icon == null ? 0 : 24,
                  ),
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: style.$2,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                if (icon != null)
                  PositionedDirectional(
                    start: 0,
                    child: Icon(icon, color: style.$2, size: 16),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
