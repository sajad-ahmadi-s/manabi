import 'package:flutter/widgets.dart';

import '../../theme/azmoon_saz_theme.dart';
import '../text/azmoon_saz_text.dart';
import 'azmoon_saz_surface.dart';

final class AzmoonSazValueSurface extends StatelessWidget {
  const AzmoonSazValueSurface({
    required this.label,
    required this.value,
    super.key,
    this.description,
  });

  final String label;
  final String value;
  final String? description;

  @override
  Widget build(BuildContext context) {
    final theme = AzmoonSazTheme.of(context);

    return AzmoonSazSurface(
      padding: EdgeInsets.all(theme.spacing.sp5),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          AzmoonSazText.caption(label),
          SizedBox(height: theme.spacing.sp2),
          AzmoonSazText.h2(value),
          if (description != null) SizedBox(height: theme.spacing.sp2),
          if (description != null) AzmoonSazText.small(description!),
        ],
      ),
    );
  }
}
