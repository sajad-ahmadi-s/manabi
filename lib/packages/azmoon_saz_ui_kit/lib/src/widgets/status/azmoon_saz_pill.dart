import 'package:flutter/widgets.dart';

import '../../theme/azmoon_saz_theme.dart';
import '../../theme/azmoon_saz_theme_data.dart';

enum AzmoonSazPillTone { neutral, success, gold, warning, info, ai }

final class AzmoonSazPill extends StatelessWidget {
  const AzmoonSazPill({
    required this.label,
    super.key,
    this.tone = AzmoonSazPillTone.neutral,
    this.dot = false,
  });

  final String label;
  final AzmoonSazPillTone tone;
  final bool dot;

  @override
  Widget build(BuildContext context) {
    final theme = AzmoonSazTheme.of(context);
    final style = _AzmoonSazPillStyle.from(theme, tone);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: style.backgroundColor,
        borderRadius: BorderRadius.circular(theme.radius.pill),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 11),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (dot)
              SizedBox.square(
                dimension: 6,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: style.foregroundColor,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
            if (dot) const SizedBox(width: 6),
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
    );
  }
}

final class _AzmoonSazPillStyle {
  const _AzmoonSazPillStyle({
    required this.backgroundColor,
    required this.foregroundColor,
  });

  factory _AzmoonSazPillStyle.from(
    AzmoonSazThemeData theme,
    AzmoonSazPillTone tone,
  ) {
    final colors = theme.colors;

    return switch (tone) {
      AzmoonSazPillTone.neutral => _AzmoonSazPillStyle(
        backgroundColor: const Color(0x00000000),
        foregroundColor: colors.ink2,
      ),
      AzmoonSazPillTone.success => _AzmoonSazPillStyle(
        backgroundColor: colors.successTint,
        foregroundColor: colors.success,
      ),
      AzmoonSazPillTone.gold => _AzmoonSazPillStyle(
        backgroundColor: colors.goldTint,
        foregroundColor: const Color(0xFF9A6B1E),
      ),
      AzmoonSazPillTone.warning => _AzmoonSazPillStyle(
        backgroundColor: colors.terracottaTint,
        foregroundColor: colors.terracotta,
      ),
      AzmoonSazPillTone.info => _AzmoonSazPillStyle(
        backgroundColor: colors.infoTint,
        foregroundColor: colors.info,
      ),
      AzmoonSazPillTone.ai => _AzmoonSazPillStyle(
        backgroundColor: colors.aiTint,
        foregroundColor: colors.ai3,
      ),
    };
  }

  final Color backgroundColor;
  final Color foregroundColor;
}
