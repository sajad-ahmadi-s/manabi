import 'package:flutter/widgets.dart';

import '../../theme/azmoon_saz_theme.dart';
import '../../tokens/azmoon_saz_typography.dart';
import '../icons/azmoon_saz_icon.dart';
import '../icons/azmoon_saz_icon_kind.dart';

final class AzmoonSazPagination extends StatelessWidget {
  const AzmoonSazPagination({
    required this.currentPage,
    required this.totalPages,
    super.key,
    this.onPageChanged,
  }) : assert(currentPage > 0),
       assert(totalPages > 0);

  final int currentPage;
  final int totalPages;
  final ValueChanged<int>? onPageChanged;

  @override
  Widget build(BuildContext context) {
    final theme = AzmoonSazTheme.of(context);
    final selectedPage = currentPage.clamp(1, totalPages).toInt();
    final canGoBack = onPageChanged != null && selectedPage > 1;
    final canGoForward = onPageChanged != null && selectedPage < totalPages;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        _AzmoonSazPaginationIconButton(
          icon: AzmoonSazIconKind.left,
          semanticLabel: 'Previous page',
          onPressed: canGoBack ? () => onPageChanged!(selectedPage - 1) : null,
        ),
        SizedBox(width: theme.spacing.sp2),
        for (var page = 1; page <= totalPages; page += 1) ...<Widget>[
          _AzmoonSazPaginationPageButton(
            page: page,
            selected: page == selectedPage,
            onPressed: page == selectedPage || onPageChanged == null
                ? null
                : () => onPageChanged!(page),
          ),
          if (page < totalPages) SizedBox(width: theme.spacing.sp2),
        ],
        SizedBox(width: theme.spacing.sp2),
        _AzmoonSazPaginationIconButton(
          icon: AzmoonSazIconKind.right,
          semanticLabel: 'Next page',
          onPressed: canGoForward
              ? () => onPageChanged!(selectedPage + 1)
              : null,
        ),
      ],
    );
  }
}

final class _AzmoonSazPaginationIconButton extends StatelessWidget {
  const _AzmoonSazPaginationIconButton({
    required this.icon,
    required this.semanticLabel,
    required this.onPressed,
  });

  final AzmoonSazIconKind icon;
  final String semanticLabel;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = AzmoonSazTheme.of(context);
    final isInteractive = onPressed != null;

    return Semantics(
      button: true,
      enabled: isInteractive,
      label: semanticLabel,
      child: Opacity(
        opacity: isInteractive ? 1 : 0.4,
        child: FocusableActionDetector(
          enabled: isInteractive,
          mouseCursor: isInteractive
              ? SystemMouseCursors.click
              : SystemMouseCursors.basic,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onPressed,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: theme.colors.cream1,
                borderRadius: BorderRadius.circular(theme.radius.sm),
                border: Border.all(color: theme.colors.cream2),
              ),
              child: SizedBox.square(
                dimension: 34,
                child: Center(
                  child: AzmoonSazIcon(
                    kind: icon,
                    size: 15,
                    stroke: 1.8,
                    color: theme.colors.ink2,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

final class _AzmoonSazPaginationPageButton extends StatelessWidget {
  const _AzmoonSazPaginationPageButton({
    required this.page,
    required this.selected,
    required this.onPressed,
  });

  final int page;
  final bool selected;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = AzmoonSazTheme.of(context);
    final isInteractive = onPressed != null;
    final borderColor = selected ? theme.colors.sage0 : theme.colors.cream2;
    final backgroundColor = selected ? theme.colors.sage0 : theme.colors.cream1;
    final foregroundColor = selected
        ? const Color(0xFFFFFFFF)
        : theme.colors.ink2;

    return Semantics(
      button: true,
      enabled: selected || isInteractive,
      label: 'Page $page',
      selected: selected,
      child: FocusableActionDetector(
        enabled: isInteractive,
        mouseCursor: isInteractive
            ? SystemMouseCursors.click
            : SystemMouseCursors.basic,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onPressed,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: backgroundColor,
              borderRadius: BorderRadius.circular(theme.radius.sm),
              border: Border.all(color: borderColor),
            ),
            child: SizedBox.square(
              dimension: 34,
              child: Center(
                child: Text(
                  '$page',
                  style: TextStyle(
                    color: foregroundColor,
                    fontFamily: AzmoonSazTypography.jetBrainsMonoFontFamily,
                    package: AzmoonSazTypography.fontPackage,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
