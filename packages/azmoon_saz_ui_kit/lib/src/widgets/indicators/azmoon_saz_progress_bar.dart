import 'package:flutter/widgets.dart';

import '../../theme/azmoon_saz_theme.dart';

final class AzmoonSazProgressBar extends StatelessWidget {
  const AzmoonSazProgressBar({
    required this.value,
    super.key,
    this.width,
    this.height = 8,
    this.gradient = false,
  });

  final double value;
  final double? width;
  final double height;
  final bool gradient;

  @override
  Widget build(BuildContext context) {
    final theme = AzmoonSazTheme.of(context);
    final effectiveValue = value.clamp(0, 1).toDouble();
    final radius = BorderRadius.circular(height / 2);

    return SizedBox(
      width: width,
      height: height,
      child: ClipRRect(
        borderRadius: radius,
        child: DecoratedBox(
          decoration: BoxDecoration(color: theme.colors.cream2),
          child: Align(
            alignment: Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: effectiveValue,
              heightFactor: 1,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: radius,
                  color: gradient ? null : theme.colors.sage0,
                  gradient: gradient
                      ? LinearGradient(
                          colors: <Color>[
                            theme.colors.ai3,
                            theme.colors.ai4,
                            theme.colors.ai5,
                          ],
                        )
                      : null,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
