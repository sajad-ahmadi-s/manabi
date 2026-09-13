import 'package:flutter/material.dart' show CircularProgressIndicator;
import 'package:flutter/widgets.dart';

import '../../theme/azmoon_saz_theme.dart';
import '../../theme/azmoon_saz_theme_data.dart';
import '../effects/azmoon_saz_pressable.dart';
import '../icons/azmoon_saz_icon.dart';
import '../icons/azmoon_saz_icon_kind.dart';
import 'azmoon_saz_action_size.dart';
import 'azmoon_saz_action_variant.dart';

final class AzmoonSazAction extends StatelessWidget {
  const AzmoonSazAction({
    required this.label,
    required this.onPressed,
    super.key,
    this.variant = AzmoonSazActionVariant.primary,
    this.size = AzmoonSazActionSize.medium,
    this.leadingIcon,
    this.trailingIcon,
    this.isLoading = false,
  });

  const AzmoonSazAction.primary({
    required this.label,
    required this.onPressed,
    super.key,
    this.size = AzmoonSazActionSize.medium,
    this.leadingIcon,
    this.trailingIcon,
    this.isLoading = false,
  }) : variant = AzmoonSazActionVariant.primary;

  const AzmoonSazAction.secondary({
    required this.label,
    required this.onPressed,
    super.key,
    this.size = AzmoonSazActionSize.medium,
    this.leadingIcon,
    this.trailingIcon,
    this.isLoading = false,
  }) : variant = AzmoonSazActionVariant.secondary;

  const AzmoonSazAction.quiet({
    required this.label,
    required this.onPressed,
    super.key,
    this.size = AzmoonSazActionSize.medium,
    this.leadingIcon,
    this.trailingIcon,
    this.isLoading = false,
  }) : variant = AzmoonSazActionVariant.quiet;

  const AzmoonSazAction.gold({
    required this.label,
    required this.onPressed,
    super.key,
    this.size = AzmoonSazActionSize.medium,
    this.leadingIcon,
    this.trailingIcon,
    this.isLoading = false,
  }) : variant = AzmoonSazActionVariant.gold;

  const AzmoonSazAction.danger({
    required this.label,
    required this.onPressed,
    super.key,
    this.size = AzmoonSazActionSize.medium,
    this.leadingIcon,
    this.trailingIcon,
    this.isLoading = false,
  }) : variant = AzmoonSazActionVariant.danger;

  final String label;
  final VoidCallback? onPressed;
  final AzmoonSazActionVariant variant;
  final AzmoonSazActionSize size;
  final AzmoonSazIconKind? leadingIcon;
  final AzmoonSazIconKind? trailingIcon;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final theme = AzmoonSazTheme.of(context);
    final actionSize = _AzmoonSazActionSizeStyle.from(size);
    final actionVariant = _AzmoonSazActionVariantStyle.from(theme, variant);
    final effectiveOnPressed = isLoading ? null : onPressed;
    final isDisabled = onPressed == null;
    final isInteractive = effectiveOnPressed != null;
    final showLeadingIcon = !isLoading && leadingIcon != null;
    final showTrailingIcon = !isLoading && trailingIcon != null;

    return Opacity(
      opacity: isDisabled ? 0.4 : 1,
      child: AzmoonSazPressable(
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
                size: _AzmoonSazActionIcon.size,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  if (isLoading)
                    _AzmoonSazActionSpinner(color: actionVariant.spinnerColor),
                  if (isLoading && label.isNotEmpty) const _AzmoonSazGap(),
                  if (showLeadingIcon)
                    _AzmoonSazActionIcon(
                      kind: leadingIcon!,
                      color: actionVariant.foregroundColor,
                    ),
                  if (showLeadingIcon && label.isNotEmpty)
                    const _AzmoonSazGap(),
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
                    const _AzmoonSazGap(),
                  if (showTrailingIcon)
                    _AzmoonSazActionIcon(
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

final class _AzmoonSazActionSizeStyle {
  const _AzmoonSazActionSizeStyle({
    required this.padding,
    required this.fontSize,
  });

  factory _AzmoonSazActionSizeStyle.from(AzmoonSazActionSize size) {
    return switch (size) {
      AzmoonSazActionSize.small => const _AzmoonSazActionSizeStyle(
        padding: EdgeInsets.symmetric(vertical: 8, horizontal: 15),
        fontSize: 13,
      ),
      AzmoonSazActionSize.medium => const _AzmoonSazActionSizeStyle(
        padding: EdgeInsets.symmetric(vertical: 11, horizontal: 20),
        fontSize: 14,
      ),
      AzmoonSazActionSize.large => const _AzmoonSazActionSizeStyle(
        padding: EdgeInsets.symmetric(vertical: 14, horizontal: 28),
        fontSize: 15,
      ),
    };
  }

  final EdgeInsets padding;
  final double fontSize;
}

final class _AzmoonSazActionVariantStyle {
  const _AzmoonSazActionVariantStyle({
    required this.backgroundColor,
    required this.foregroundColor,
    required this.borderColor,
    required this.spinnerColor,
    this.shadows,
  });

  factory _AzmoonSazActionVariantStyle.from(
    AzmoonSazThemeData theme,
    AzmoonSazActionVariant variant,
  ) {
    final colors = theme.colors;

    return switch (variant) {
      AzmoonSazActionVariant.primary => _AzmoonSazActionVariantStyle(
        backgroundColor: colors.sage0,
        foregroundColor: const Color(0xFFFFFFFF),
        borderColor: colors.sage0,
        spinnerColor: const Color(0xFFFFFFFF),
        shadows: theme.elevation.button,
      ),
      AzmoonSazActionVariant.secondary => _AzmoonSazActionVariantStyle(
        backgroundColor: colors.cream1,
        foregroundColor: colors.ink1,
        borderColor: colors.creamShadow,
        spinnerColor: colors.ink2,
      ),
      AzmoonSazActionVariant.quiet => _AzmoonSazActionVariantStyle(
        backgroundColor: const Color(0x00000000),
        foregroundColor: colors.ink2,
        borderColor: const Color(0x00000000),
        spinnerColor: colors.ink2,
      ),
      AzmoonSazActionVariant.gold => _AzmoonSazActionVariantStyle(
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
      AzmoonSazActionVariant.danger => _AzmoonSazActionVariantStyle(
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

final class _AzmoonSazActionIcon extends StatelessWidget {
  const _AzmoonSazActionIcon({required this.kind, required this.color});

  static const double size = 15;
  static const double stroke = 2;

  final AzmoonSazIconKind kind;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return AzmoonSazIcon(kind: kind, size: size, stroke: stroke, color: color);
  }
}

final class _AzmoonSazActionSpinner extends StatelessWidget {
  const _AzmoonSazActionSpinner({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: 14,
      child: CircularProgressIndicator(strokeWidth: 2, color: color),
    );
  }
}

final class _AzmoonSazGap extends StatelessWidget {
  const _AzmoonSazGap();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(width: 8);
  }
}
