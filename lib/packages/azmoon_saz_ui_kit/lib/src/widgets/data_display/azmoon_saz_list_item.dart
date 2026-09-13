import 'package:flutter/widgets.dart';

import '../../theme/azmoon_saz_theme.dart';
import '../icons/azmoon_saz_icon.dart';
import '../icons/azmoon_saz_icon_kind.dart';
import 'azmoon_saz_data_row.dart';

final class AzmoonSazListItem extends StatelessWidget {
  const AzmoonSazListItem({
    required this.title,
    super.key,
    this.leading,
    this.icon,
    this.iconColor,
    this.subtitle,
    this.trailing,
  });

  final Widget? leading;
  final AzmoonSazIconKind? icon;
  final Color? iconColor;
  final String title;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final iconKind = icon;
    final listLeading =
        leading ??
        (iconKind == null
            ? null
            : _AzmoonSazListItemIcon(kind: iconKind, color: iconColor));

    return AzmoonSazDataRow(
      leading: listLeading,
      title: title,
      subtitle: subtitle,
      trailing: trailing,
    );
  }
}

final class _AzmoonSazListItemIcon extends StatelessWidget {
  const _AzmoonSazListItemIcon({required this.kind, required this.color});

  final AzmoonSazIconKind kind;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = AzmoonSazTheme.of(context);
    final iconColor = color ?? theme.colors.ai3;
    final backgroundColor = color == null
        ? theme.colors.sage3
        : color!.withValues(alpha: 0.12);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(9),
      ),
      child: SizedBox.square(
        dimension: 36,
        child: Center(
          child: AzmoonSazIcon(
            kind: kind,
            size: 17,
            stroke: 1.7,
            color: iconColor,
          ),
        ),
      ),
    );
  }
}
