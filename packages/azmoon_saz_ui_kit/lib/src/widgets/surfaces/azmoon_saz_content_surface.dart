import 'package:flutter/widgets.dart';

import '../../theme/azmoon_saz_theme.dart';
import '../text/azmoon_saz_text.dart';
import 'azmoon_saz_surface.dart';

final class AzmoonSazContentSurface extends StatelessWidget {
  const AzmoonSazContentSurface({
    required this.child,
    super.key,
    this.title,
    this.subtitle,
    this.trailing,
  });

  final String? title;
  final String? subtitle;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = AzmoonSazTheme.of(context);
    final hasHeading = title != null || subtitle != null;
    final hasHeader = hasHeading || trailing != null;

    return AzmoonSazSurface(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (hasHeader)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                if (hasHeading)
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        if (title != null) AzmoonSazText.h3(title!),
                        if (title != null && subtitle != null)
                          SizedBox(height: theme.spacing.sp1),
                        if (subtitle != null) AzmoonSazText.small(subtitle!),
                      ],
                    ),
                  )
                else
                  const Spacer(),
                if (trailing != null && hasHeading)
                  SizedBox(width: theme.spacing.sp4),
                ?trailing,
              ],
            ),
          if (hasHeader) SizedBox(height: theme.spacing.sp4),
          child,
        ],
      ),
    );
  }
}
