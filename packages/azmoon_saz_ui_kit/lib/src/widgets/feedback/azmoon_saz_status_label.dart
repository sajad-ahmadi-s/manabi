import 'package:flutter/widgets.dart';

import '../../theme/azmoon_saz_theme.dart';
import '../../theme/azmoon_saz_theme_data.dart';

enum AzmoonSazStatusLabelTone {
  neutral,
  success,
  gold,
  warning,
  danger,
  info,
  ai,
}

final class AzmoonSazStatusLabel extends StatelessWidget {
  const AzmoonSazStatusLabel({
    required this.label,
    super.key,
    this.tone = AzmoonSazStatusLabelTone.neutral,
    this.showDot = false,
    this.alignment = Alignment.centerLeft,
  });

  final String label;
  final AzmoonSazStatusLabelTone tone;
  final bool showDot;
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) {
    final theme = AzmoonSazTheme.of(context);
    final style = _AzmoonSazStatusLabelStyle.from(theme, tone);

    return Align(
      alignment: alignment,
      widthFactor: 1,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: style.backgroundColor,
          borderRadius: BorderRadius.circular(theme.radius.pill),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 11),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (showDot)
                _AzmoonSazStatusLabelDot(color: style.foregroundColor),
              if (showDot) const SizedBox(width: 6),
              Text(
                label,
                softWrap: false,
                style: TextStyle(
                  color: style.foregroundColor,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.115,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

final class _AzmoonSazStatusLabelDot extends StatelessWidget {
  const _AzmoonSazStatusLabelDot({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: 6,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(3),
        ),
      ),
    );
  }
}

final class _AzmoonSazStatusLabelStyle {
  const _AzmoonSazStatusLabelStyle({
    required this.backgroundColor,
    required this.foregroundColor,
  });

  factory _AzmoonSazStatusLabelStyle.from(
    AzmoonSazThemeData theme,
    AzmoonSazStatusLabelTone tone,
  ) {
    final colors = theme.colors;

    return switch (tone) {
      AzmoonSazStatusLabelTone.neutral => _AzmoonSazStatusLabelStyle(
        backgroundColor: colors.cream0,
        foregroundColor: colors.ink2,
      ),
      AzmoonSazStatusLabelTone.success => _AzmoonSazStatusLabelStyle(
        backgroundColor: colors.successTint,
        foregroundColor: colors.success,
      ),
      AzmoonSazStatusLabelTone.gold => _AzmoonSazStatusLabelStyle(
        backgroundColor: colors.goldTint,
        foregroundColor: const Color(0xFF9A6B1E),
      ),
      AzmoonSazStatusLabelTone.warning => _AzmoonSazStatusLabelStyle(
        backgroundColor: colors.terracottaTint,
        foregroundColor: colors.terracotta,
      ),
      AzmoonSazStatusLabelTone.danger => _AzmoonSazStatusLabelStyle(
        backgroundColor: colors.terracottaTint,
        foregroundColor: colors.terracotta,
      ),
      AzmoonSazStatusLabelTone.info => _AzmoonSazStatusLabelStyle(
        backgroundColor: colors.infoTint,
        foregroundColor: colors.info,
      ),
      AzmoonSazStatusLabelTone.ai => _AzmoonSazStatusLabelStyle(
        backgroundColor: colors.aiTint,
        foregroundColor: colors.ai3,
      ),
    };
  }

  final Color backgroundColor;
  final Color foregroundColor;
}
