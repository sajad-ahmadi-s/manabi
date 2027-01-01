import 'package:material_ui/material_ui.dart';

final class AppSegmentedOption<T> {
  const AppSegmentedOption({required this.value, required this.label});
  final T value;
  final String label;
}

final class AppSegmentedChoice<T> extends StatelessWidget {
  const AppSegmentedChoice({
    required this.options,
    required this.value,
    super.key,
    this.onChanged,
  });
  final List<AppSegmentedOption<T>> options;
  final T value;
  final ValueChanged<T>? onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final selectedBackground = Color.alphaBlend(
      colors.primary.withValues(alpha: 0.24),
      colors.surfaceContainerLow,
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Row(
          children: options.map((option) {
            final selected = option.value == value;
            return Expanded(
              child: Semantics(
                button: true,
                selected: selected,
                enabled: onChanged != null,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onChanged == null
                      ? null
                      : () => onChanged!(option.value),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: selected ? selectedBackground : Colors.transparent,
                      borderRadius: BorderRadius.circular(999),
                      boxShadow: selected
                          ? [
                              const BoxShadow(
                                color: Color(0x24000000),
                                blurRadius: 8,
                                offset: Offset(0, 2),
                              ),
                            ]
                          : null,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                      child: Text(
                        option.label,
                        maxLines: 1,
                        textAlign: TextAlign.center,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: selected
                              ? colors.onSurface
                              : colors.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}
