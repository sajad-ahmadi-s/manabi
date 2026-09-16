import 'package:flutter/material.dart';

import 'package:azmoon_saz/app/widgets/app_pressable.dart';

enum AppActionVariant { primary, secondary, quiet, danger }

final class AppAction extends StatelessWidget {
  const AppAction({
    required this.label,
    required this.onPressed,
    super.key,
    this.variant = AppActionVariant.primary,
    this.icon,
    this.isLoading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppActionVariant variant;
  final IconData? icon;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final effectiveOnPressed = isLoading ? null : onPressed;
    final isDisabled = onPressed == null;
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
      opacity: isDisabled ? .4 : 1,
      child: AppPressable(
        onTap: effectiveOnPressed,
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
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (isLoading)
                  SizedBox.square(
                    dimension: 14,
                    child: CircularProgressIndicator(
                      color: style.$2,
                      strokeWidth: 2,
                    ),
                  ),
                if (isLoading && label.isNotEmpty) const SizedBox(width: 8),
                if (!isLoading && icon != null)
                  Icon(icon, color: style.$2, size: 16),
                if (!isLoading && icon != null && label.isNotEmpty)
                  const SizedBox(width: 8),
                Text(
                  label,
                  softWrap: false,
                  style: TextStyle(
                    color: style.$2,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
