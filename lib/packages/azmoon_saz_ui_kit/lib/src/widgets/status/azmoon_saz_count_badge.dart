import 'package:flutter/widgets.dart';

import '../../theme/azmoon_saz_theme.dart';

enum AzmoonSazCountBadgeTone { neutral, ai, danger }

final class AzmoonSazCountBadge extends StatelessWidget {
  const AzmoonSazCountBadge({
    required this.label,
    super.key,
    this.tone = AzmoonSazCountBadgeTone.neutral,
  });

  final String label;
  final AzmoonSazCountBadgeTone tone;

  @override
  Widget build(BuildContext context) {
    final theme = AzmoonSazTheme.of(context);
    final color = switch (tone) {
      AzmoonSazCountBadgeTone.ai => theme.colors.ai3,
      AzmoonSazCountBadgeTone.danger => theme.colors.terracotta,
      AzmoonSazCountBadgeTone.neutral => theme.colors.sage0,
    };

    return DecoratedBox(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(9),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 5),
          child: Align(
            alignment: Alignment.center,
            widthFactor: 1,
            heightFactor: 1,
            child: Text(
              label,
              style: const TextStyle(
                color: Color(0xFFFFFFFF),
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
