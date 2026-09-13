import 'package:flutter/widgets.dart';

import '../../theme/azmoon_saz_theme.dart';
import '../../tokens/azmoon_saz_typography.dart';

final class AzmoonSazKeyValue extends StatelessWidget {
  const AzmoonSazKeyValue({
    required this.label,
    required this.value,
    super.key,
    this.description,
    this.mono = false,
  });

  final String label;
  final String value;
  final String? description;
  final bool mono;

  @override
  Widget build(BuildContext context) {
    final theme = AzmoonSazTheme.of(context);
    final valueStyle = TextStyle(
      color: theme.colors.ink0,
      fontSize: 13.5,
      fontWeight: FontWeight.w500,
      fontFamily: mono ? AzmoonSazTypography.jetBrainsMonoFontFamily : null,
      package: mono ? AzmoonSazTypography.fontPackage : null,
    );

    return SizedBox(
      width: double.infinity,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: theme.spacing.sp3),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: theme.colors.ink2, fontSize: 13),
                  ),
                  if (description != null) SizedBox(height: theme.spacing.sp1),
                  if (description != null)
                    Text(
                      description!,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: theme.colors.ink3, fontSize: 12),
                    ),
                ],
              ),
            ),
            SizedBox(width: theme.spacing.sp4),
            Expanded(
              child: Align(
                alignment: Alignment.centerRight,
                child: Text(
                  value,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.end,
                  style: valueStyle,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

final class AzmoonSazKeyValueRow {
  const AzmoonSazKeyValueRow({
    required this.label,
    required this.value,
    this.mono = false,
  });

  final String label;
  final String value;
  final bool mono;
}

final class AzmoonSazKeyValueList extends StatelessWidget {
  const AzmoonSazKeyValueList({required this.rows, super.key});

  final List<AzmoonSazKeyValueRow> rows;

  @override
  Widget build(BuildContext context) {
    assert(rows.isNotEmpty, 'AzmoonSazKeyValueList requires at least one row.');
    return SizedBox(
      width: double.infinity,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          for (var index = 0; index < rows.length; index += 1)
            _AzmoonSazKeyValueListRow(
              row: rows[index],
              hasDivider: index < rows.length - 1,
            ),
        ],
      ),
    );
  }
}

final class _AzmoonSazKeyValueListRow extends StatelessWidget {
  const _AzmoonSazKeyValueListRow({
    required this.row,
    required this.hasDivider,
  });

  final AzmoonSazKeyValueRow row;
  final bool hasDivider;

  @override
  Widget build(BuildContext context) {
    final theme = AzmoonSazTheme.of(context);
    final valueStyle = TextStyle(
      color: theme.colors.ink0,
      fontSize: 13.5,
      fontWeight: FontWeight.w500,
      fontFamily: row.mono ? AzmoonSazTypography.jetBrainsMonoFontFamily : null,
      package: row.mono ? AzmoonSazTypography.fontPackage : null,
    );

    return DecoratedBox(
      decoration: BoxDecoration(
        border: hasDivider
            ? Border(bottom: BorderSide(color: theme.colors.cream2))
            : null,
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: theme.spacing.sp3),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Text(
                row.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: theme.colors.ink3, fontSize: 13),
              ),
            ),
            SizedBox(width: theme.spacing.sp4),
            Expanded(
              child: Align(
                alignment: Alignment.centerRight,
                child: Text(
                  row.value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.end,
                  style: valueStyle,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
