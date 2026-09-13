import 'package:ui_kit/ui_kit.dart';
import 'package:flutter/widgets.dart';

final class ReferenceSubsection extends StatelessWidget {
  const ReferenceSubsection({
    required this.label,
    required this.child,
    super.key,
  });

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = ElvaTheme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          label.toUpperCase(),
          style: TextStyle(
            color: theme.colors.ink3,
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.54,
          ),
        ),
        SizedBox(height: theme.spacing.sp4 - 2),
        child,
      ],
    );
  }
}
