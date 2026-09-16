import 'package:flutter/material.dart';

import 'package:azmoon_saz/features/settings/models/app_color_scheme.dart';
import 'package:azmoon_saz/app/theme/tokens/app_color_tokens.dart';

final class AppColorSchemePreview extends StatelessWidget {
  const AppColorSchemePreview({required this.colorScheme, super.key});

  final AppColorScheme colorScheme;

  @override
  Widget build(BuildContext context) {
    final colors = AppColorTokens.resolve(colorScheme);
    return Container(
      width: 26,
      height: 26,
      decoration: BoxDecoration(
        color: colors.seed,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: colors.seed.withValues(alpha: 0.7)),
      ),
    );
  }
}
