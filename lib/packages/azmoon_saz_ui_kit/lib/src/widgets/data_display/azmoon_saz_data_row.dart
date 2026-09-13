import 'package:flutter/widgets.dart';

import '../../theme/azmoon_saz_theme.dart';
import '../text/azmoon_saz_text.dart';

final class AzmoonSazDataRow extends StatelessWidget {
  const AzmoonSazDataRow({
    required this.title,
    super.key,
    this.leading,
    this.subtitle,
    this.trailing,
  });

  final Widget? leading;
  final String title;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = AzmoonSazTheme.of(context);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colors.cream1,
        borderRadius: BorderRadius.circular(theme.radius.md),
        border: Border.all(color: theme.colors.cream2),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          vertical: theme.spacing.sp3,
          horizontal: theme.spacing.sp4,
        ),
        child: Row(
          children: <Widget>[
            ?leading,
            if (leading != null) SizedBox(width: theme.spacing.sp3),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  AzmoonSazText.body(
                    title,
                    color: theme.colors.ink0,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (subtitle != null) SizedBox(height: theme.spacing.sp1),
                  if (subtitle != null)
                    AzmoonSazText.caption(
                      subtitle!,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                ],
              ),
            ),
            if (trailing != null) SizedBox(width: theme.spacing.sp3),
            ?trailing,
          ],
        ),
      ),
    );
  }
}
