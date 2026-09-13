import 'package:ui_kit/ui_kit.dart';
import 'package:flutter/widgets.dart';

final class ReferenceMetric extends StatelessWidget {
  const ReferenceMetric({required this.label, required this.value, super.key});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = ElvaTheme.of(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        ElvaText.eyebrow(label),
        SizedBox(height: theme.spacing.sp1 + 1),
        Text(
          value,
          style: TextStyle(
            color: theme.colors.ink0,
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
