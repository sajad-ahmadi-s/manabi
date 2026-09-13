import 'package:flutter/widgets.dart';

import '../../theme/azmoon_saz_theme.dart';
import '../text/azmoon_saz_text.dart';
import 'azmoon_saz_surface.dart';

final class AzmoonSazSurfaceRow extends StatelessWidget {
  const AzmoonSazSurfaceRow({
    required this.leading,
    required this.title,
    super.key,
    this.subtitle,
    this.trailing,
  });

  final Widget leading;
  final String title;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = AzmoonSazTheme.of(context);

    return AzmoonSazSurface(
      variant: AzmoonSazSurfaceVariant.row,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          leading,
          SizedBox(width: theme.spacing.sp3),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                AzmoonSazText.body(title, color: theme.colors.ink0),
                if (subtitle != null) SizedBox(height: theme.spacing.sp1),
                if (subtitle != null) AzmoonSazText.caption(subtitle!),
              ],
            ),
          ),
          if (trailing != null) SizedBox(width: theme.spacing.sp3),
          ?trailing,
        ],
      ),
    );
  }
}
