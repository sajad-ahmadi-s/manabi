import 'package:flutter/widgets.dart';
import 'package:ui_kit/ui_kit.dart';
import 'package:manabi/app/widgets/app_action.dart';

/// The kit uses a single-line label. Allow a wrapping label at large text sizes.
final class AccountAction extends StatelessWidget {
  const AccountAction({
    required this.label,
    required this.onPressed,
    this.secondary = false,
    this.isLoading = false,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool secondary;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.textScalerOf(context).scale(14) > 18) {
      return AppAction(
        label: label,
        onPressed: onPressed,
        isLoading: isLoading,
        variant: secondary
            ? AppActionVariant.secondary
            : AppActionVariant.primary,
      );
    }
    return UiAction(
      label: label,
      onPressed: onPressed,
      isLoading: isLoading,
      variant: secondary ? UiActionVariant.secondary : UiActionVariant.primary,
    );
  }
}
