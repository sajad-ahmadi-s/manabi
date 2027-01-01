import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

/// Identifies the current authoring section without locking navigation.
final class AuthoringHeader extends StatelessWidget {
  const AuthoringHeader({
    required this.section,
    required this.position,
    super.key,
  }) : assert(position >= 1 && position <= sectionCount);

  static const sectionCount = 4;
  final String section;
  final int position;

  @override
  Widget build(BuildContext context) {
    final colors = UiTheme.of(context).colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        UiText.small('$position / $sectionCount', color: colors.ink2),
        const SizedBox(height: UiSpacing.sp2),
        Row(
          children: [
            for (var index = 1; index <= sectionCount; index++) ...[
              Expanded(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: index <= position
                        ? colors.primary
                        : colors.creamShadow,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const SizedBox(height: 4),
                ),
              ),
              if (index < sectionCount) const SizedBox(width: UiSpacing.sp1),
            ],
          ],
        ),
        const SizedBox(height: UiSpacing.sp3),
        UiText.h2(section),
      ],
    );
  }
}
