import 'package:flutter/widgets.dart';

import '../../theme/azmoon_saz_theme.dart';

final class AzmoonSazTable extends StatelessWidget {
  const AzmoonSazTable({
    required this.columnLabels,
    required this.rows,
    super.key,
    this.columnFlexes,
    this.columnAlignments,
  });

  final List<String> columnLabels;
  final List<List<Widget>> rows;
  final List<int>? columnFlexes;
  final List<AlignmentGeometry>? columnAlignments;

  @override
  Widget build(BuildContext context) {
    assert(
      columnLabels.isNotEmpty,
      'AzmoonSazTable requires at least one column.',
    );
    assert(
      columnFlexes == null || columnFlexes!.length == columnLabels.length,
      'columnFlexes must match columnLabels length.',
    );
    assert(
      columnFlexes == null || columnFlexes!.every((flex) => flex > 0),
      'columnFlexes must contain only positive values.',
    );
    assert(
      columnAlignments == null ||
          columnAlignments!.length == columnLabels.length,
      'columnAlignments must match columnLabels length.',
    );
    assert(
      rows.every((row) => row.length == columnLabels.length),
      'Every row must have the same number of cells as columnLabels.',
    );

    final theme = AzmoonSazTheme.of(context);

    return ClipRRect(
      borderRadius: BorderRadius.circular(theme.radius.lg),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: theme.colors.cream1,
          borderRadius: BorderRadius.circular(theme.radius.lg),
          border: Border.all(color: theme.colors.cream2),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _AzmoonSazTableHeader(
              columnLabels: columnLabels,
              columnFlexes: columnFlexes,
              columnAlignments: columnAlignments,
            ),
            for (var index = 0; index < rows.length; index += 1)
              _AzmoonSazTableBodyRow(
                cells: rows[index],
                columnFlexes: columnFlexes,
                columnAlignments: columnAlignments,
                hasDivider: index < rows.length - 1,
              ),
          ],
        ),
      ),
    );
  }
}

final class _AzmoonSazTableHeader extends StatelessWidget {
  const _AzmoonSazTableHeader({
    required this.columnLabels,
    this.columnFlexes,
    this.columnAlignments,
  });

  final List<String> columnLabels;
  final List<int>? columnFlexes;
  final List<AlignmentGeometry>? columnAlignments;

  @override
  Widget build(BuildContext context) {
    final theme = AzmoonSazTheme.of(context);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colors.cream0,
        border: Border(bottom: BorderSide(color: theme.colors.cream2)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 20),
        child: Row(
          children: <Widget>[
            for (var index = 0; index < columnLabels.length; index += 1)
              Expanded(
                flex: columnFlexes?[index] ?? 1,
                child: Align(
                  alignment: columnAlignments?[index] ?? Alignment.centerLeft,
                  child: Text(
                    columnLabels[index],
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: _textAlignForAlignment(columnAlignments?[index]),
                    style: TextStyle(
                      color: theme.colors.ink3,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.6,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

final class _AzmoonSazTableBodyRow extends StatelessWidget {
  const _AzmoonSazTableBodyRow({
    required this.cells,
    required this.hasDivider,
    this.columnFlexes,
    this.columnAlignments,
  });

  final List<Widget> cells;
  final bool hasDivider;
  final List<int>? columnFlexes;
  final List<AlignmentGeometry>? columnAlignments;

  @override
  Widget build(BuildContext context) {
    final theme = AzmoonSazTheme.of(context);

    return DecoratedBox(
      decoration: BoxDecoration(
        border: hasDivider
            ? Border(bottom: BorderSide(color: theme.colors.cream2))
            : null,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
        child: DefaultTextStyle(
          style: TextStyle(color: theme.colors.ink1, fontSize: 13.5),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              for (var index = 0; index < cells.length; index += 1)
                Expanded(
                  flex: columnFlexes?[index] ?? 1,
                  child: Align(
                    alignment: columnAlignments?[index] ?? Alignment.centerLeft,
                    child: cells[index],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

TextAlign _textAlignForAlignment(AlignmentGeometry? alignment) {
  return switch (alignment) {
    Alignment.bottomRight ||
    Alignment.centerRight ||
    Alignment.topRight => TextAlign.right,
    Alignment.bottomCenter ||
    Alignment.center ||
    Alignment.topCenter => TextAlign.center,
    _ => TextAlign.left,
  };
}
