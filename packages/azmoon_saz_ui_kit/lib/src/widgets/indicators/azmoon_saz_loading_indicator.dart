import 'package:flutter/material.dart' show CircularProgressIndicator;
import 'package:flutter/widgets.dart';

import '../../theme/azmoon_saz_theme.dart';

final class AzmoonSazLoadingIndicator extends StatelessWidget {
  const AzmoonSazLoadingIndicator({
    super.key,
    this.size = 18,
    this.strokeWidth = 3,
    this.color,
  });

  final double size;
  final double strokeWidth;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = AzmoonSazTheme.of(context);
    final effectiveColor = color ?? theme.colors.ai3;

    return SizedBox.square(
      dimension: size,
      child: CircularProgressIndicator(
        strokeWidth: strokeWidth,
        strokeCap: StrokeCap.round,
        color: effectiveColor,
        backgroundColor: effectiveColor.withValues(alpha: 0.18),
      ),
    );
  }
}
