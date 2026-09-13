import 'package:flutter/widgets.dart';

import '../../theme/azmoon_saz_theme.dart';
import '../../theme/azmoon_saz_theme_data.dart';

enum AzmoonSazSurfaceVariant { card, row }

final class AzmoonSazSurface extends StatelessWidget {
  const AzmoonSazSurface({
    required this.child,
    super.key,
    this.padding,
    this.width,
    this.height,
    this.variant = AzmoonSazSurfaceVariant.card,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final double? width;
  final double? height;
  final AzmoonSazSurfaceVariant variant;

  @override
  Widget build(BuildContext context) {
    final theme = AzmoonSazTheme.of(context);
    final style = _AzmoonSazSurfaceStyle.from(theme, variant);

    return SizedBox(
      width: width,
      height: height,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: theme.colors.cream1,
          border: Border.all(color: theme.colors.cream2),
          borderRadius: BorderRadius.circular(style.radius),
          boxShadow: style.shadows,
        ),
        child: Padding(padding: padding ?? style.padding, child: child),
      ),
    );
  }
}

final class _AzmoonSazSurfaceStyle {
  const _AzmoonSazSurfaceStyle({
    required this.padding,
    required this.radius,
    this.shadows,
  });

  factory _AzmoonSazSurfaceStyle.from(
    AzmoonSazThemeData theme,
    AzmoonSazSurfaceVariant variant,
  ) {
    return switch (variant) {
      AzmoonSazSurfaceVariant.card => _AzmoonSazSurfaceStyle(
        padding: EdgeInsets.all(theme.spacing.sp6),
        radius: theme.radius.xl,
        shadows: theme.elevation.shadow2,
      ),
      AzmoonSazSurfaceVariant.row => _AzmoonSazSurfaceStyle(
        padding: EdgeInsets.symmetric(
          vertical: theme.spacing.sp3,
          horizontal: theme.spacing.sp4,
        ),
        radius: theme.radius.md,
      ),
    };
  }

  final EdgeInsetsGeometry padding;
  final double radius;
  final List<BoxShadow>? shadows;
}
