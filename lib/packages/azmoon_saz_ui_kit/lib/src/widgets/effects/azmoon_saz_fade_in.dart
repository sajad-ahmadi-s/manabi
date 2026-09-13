import 'package:flutter/widgets.dart';

import '../../theme/azmoon_saz_theme.dart';

final class AzmoonSazFadeIn extends StatelessWidget {
  const AzmoonSazFadeIn({required this.child, super.key, this.duration});

  final Widget child;
  final Duration? duration;

  @override
  Widget build(BuildContext context) {
    final theme = AzmoonSazTheme.of(context);

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: duration ?? theme.motion.medium,
      curve: theme.motion.easeOut,
      child: child,
      builder: (context, opacity, child) {
        return Opacity(opacity: opacity, child: child);
      },
    );
  }
}
