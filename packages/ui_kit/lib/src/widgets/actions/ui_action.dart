import 'package:flutter/material.dart' show CircularProgressIndicator;
import 'package:flutter/widgets.dart';

import 'package:ui_kit/src/theme/ui_theme.dart';
import 'package:ui_kit/src/theme/ui_theme_data.dart';
import 'package:ui_kit/src/widgets/effects/ui_pressable.dart';
import 'package:ui_kit/src/widgets/icons/ui_icon.dart';
import 'package:ui_kit/src/widgets/icons/ui_icon_kind.dart';
import 'package:ui_kit/src/widgets/actions/ui_action_size.dart';
import 'package:ui_kit/src/widgets/actions/ui_action_variant.dart';

final class UiAction extends StatelessWidget {
  const UiAction({
    required this.label,
    required this.onPressed,
    super.key,
    this.variant = UiActionVariant.primary,
    this.size = UiActionSize.medium,
    this.leadingIcon,
    this.trailingIcon,
    this.isLoading = false,
  });

  const UiAction.primary({
    required this.label,
    required this.onPressed,
    super.key,
    this.size = UiActionSize.medium,
    this.leadingIcon,
    this.trailingIcon,
    this.isLoading = false,
  }) : variant = UiActionVariant.primary;

  const UiAction.secondary({
    required this.label,
    required this.onPressed,
    super.key,
    this.size = UiActionSize.medium,
    this.leadingIcon,
    this.trailingIcon,
    this.isLoading = false,
  }) : variant = UiActionVariant.secondary;

  const UiAction.quiet({
    required this.label,
    required this.onPressed,
    super.key,
    this.size = UiActionSize.medium,
    this.leadingIcon,
    this.trailingIcon,
    this.isLoading = false,
  }) : variant = UiActionVariant.quiet;

  const UiAction.gold({
    required this.label,
    required this.onPressed,
    super.key,
    this.size = UiActionSize.medium,
    this.leadingIcon,
    this.trailingIcon,
    this.isLoading = false,
  }) : variant = UiActionVariant.gold;

  const UiAction.danger({
    required this.label,
    required this.onPressed,
    super.key,
    this.size = UiActionSize.medium,
    this.leadingIcon,
    this.trailingIcon,
    this.isLoading = false,
  }) : variant = UiActionVariant.danger;

  final String label;
  final VoidCallback? onPressed;
  final UiActionVariant variant;
  final UiActionSize size;
  final UiIconKind? leadingIcon;
  final UiIconKind? trailingIcon;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final theme = UiTheme.of(context);
    final actionSize = _UiActionSizeStyle.from(size);
    final actionVariant = _UiActionVariantStyle.from(theme, variant);
    final effectiveOnPressed = isLoading ? null : onPressed;
    final isDisabled = onPressed == null;
    final isInteractive = effectiveOnPressed != null;
    final showLeadingIcon = !isLoading && leadingIcon != null;
    final showTrailingIcon = !isLoading && trailingIcon != null;

    return Opacity(
      opacity: isDisabled ? 0.4 : 1,
      child: UiPressable(
        enabled: isInteractive,
        onTap: effectiveOnPressed,
        semanticLabel: label,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: actionVariant.backgroundColor,
            borderRadius: BorderRadius.circular(theme.radius.pill),
            border: Border.all(color: actionVariant.borderColor),
            boxShadow: actionVariant.shadows,
          ),
          child: Padding(
            padding: actionSize.padding,
            child: IconTheme(
              data: IconThemeData(
                color: actionVariant.foregroundColor,
                size: _UiActionIcon.size,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  if (isLoading)
                    _UiActionSpinner(color: actionVariant.spinnerColor),
                  if (isLoading && label.isNotEmpty) const _UiGap(),
                  if (showLeadingIcon)
                    _UiActionIcon(
                      kind: leadingIcon!,
                      color: actionVariant.foregroundColor,
                    ),
                  if (showLeadingIcon && label.isNotEmpty)
                    const _UiGap(),
                  Text(
                    label,
                    softWrap: false,
                    style: TextStyle(
                      color: actionVariant.foregroundColor,
                      fontSize: actionSize.fontSize,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (showTrailingIcon && label.isNotEmpty)
                    const _UiGap(),
                  if (showTrailingIcon)
                    _UiActionIcon(
                      kind: trailingIcon!,
                      color: actionVariant.foregroundColor,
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

final class _UiActionSizeStyle {
  const _UiActionSizeStyle({
    required this.padding,
    required this.fontSize,
  });

  factory _UiActionSizeStyle.from(UiActionSize size) {
    return switch (size) {
      UiActionSize.small => const _UiActionSizeStyle(
        padding: EdgeInsets.symmetric(vertical: 8, horizontal: 15),
        fontSize: 13,
      ),
      UiActionSize.medium => const _UiActionSizeStyle(
        padding: EdgeInsets.symmetric(vertical: 11, horizontal: 20),
        fontSize: 14,
      ),
      UiActionSize.large => const _UiActionSizeStyle(
        padding: EdgeInsets.symmetric(vertical: 14, horizontal: 28),
        fontSize: 15,
      ),
    };
  }

  final EdgeInsets padding;
  final double fontSize;
}

final class _UiActionVariantStyle {
  const _UiActionVariantStyle({
    required this.backgroundColor,
    required this.foregroundColor,
    required this.borderColor,
    required this.spinnerColor,
    this.shadows,
  });

  factory _UiActionVariantStyle.from(
    UiThemeData theme,
    UiActionVariant variant,
  ) {
    final colors = theme.colors;

    return switch (variant) {
      UiActionVariant.primary => _UiActionVariantStyle(
        backgroundColor: colors.sage0,
        foregroundColor: const Color(0xFFFFFFFF),
        borderColor: colors.sage0,
        spinnerColor: const Color(0xFFFFFFFF),
        shadows: theme.elevation.button,
      ),
      UiActionVariant.secondary => _UiActionVariantStyle(
        backgroundColor: colors.cream1,
        foregroundColor: colors.ink1,
        borderColor: colors.creamShadow,
        spinnerColor: colors.ink2,
      ),
      UiActionVariant.quiet => _UiActionVariantStyle(
        backgroundColor: const Color(0x00000000),
        foregroundColor: colors.ink2,
        borderColor: const Color(0x00000000),
        spinnerColor: colors.ink2,
      ),
      UiActionVariant.gold => _UiActionVariantStyle(
        backgroundColor: colors.gold,
        foregroundColor: const Color(0xFFFFFFFF),
        borderColor: colors.gold,
        spinnerColor: const Color(0xFFFFFFFF),
        shadows: const <BoxShadow>[
          BoxShadow(
            color: Color.fromRGBO(192, 137, 46, 0.6),
            offset: Offset(0, 10),
            blurRadius: 22,
            spreadRadius: -12,
          ),
        ],
      ),
      UiActionVariant.danger => _UiActionVariantStyle(
        backgroundColor: colors.cream1,
        foregroundColor: colors.terracotta,
        borderColor: colors.terracottaTint,
        spinnerColor: colors.ink2,
      ),
    };
  }

  final Color backgroundColor;
  final Color foregroundColor;
  final Color borderColor;
  final Color spinnerColor;
  final List<BoxShadow>? shadows;
}

final class _UiActionIcon extends StatelessWidget {
  const _UiActionIcon({required this.kind, required this.color});

  static const double size = 15;
  static const double stroke = 2;

  final UiIconKind kind;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return UiIcon(kind: kind, size: size, stroke: stroke, color: color);
  }
}

final class _UiActionSpinner extends StatelessWidget {
  const _UiActionSpinner({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: 14,
      child: CircularProgressIndicator(strokeWidth: 2, color: color),
    );
  }
}

final class _UiGap extends StatelessWidget {
  const _UiGap();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(width: 8);
  }
}
