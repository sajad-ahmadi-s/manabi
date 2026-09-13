import 'package:flutter/material.dart' show InputDecoration, OutlineInputBorder;
import 'package:flutter/widgets.dart';

import '../../theme/azmoon_saz_theme.dart';
import '../../theme/azmoon_saz_theme_data.dart';

final class AzmoonSazFormFieldFrame extends StatelessWidget {
  const AzmoonSazFormFieldFrame({
    required this.child,
    super.key,
    this.label,
    this.hint,
    this.error,
  });

  final String? label;
  final String? hint;
  final String? error;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = AzmoonSazTheme.of(context);
    final supportingText = error ?? hint;

    return SizedBox(
      width: double.infinity,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (label != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                label!.toUpperCase(),
                style: TextStyle(
                  color: theme.colors.ink3,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.6,
                ),
              ),
            ),
          child,
          if (supportingText != null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                supportingText,
                style: TextStyle(
                  color: error == null
                      ? theme.colors.ink3
                      : theme.colors.terracotta,
                  fontSize: 11.5,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

final class AzmoonSazFormFocusFrame extends StatelessWidget {
  const AzmoonSazFormFocusFrame({
    required this.child,
    required this.enabled,
    super.key,
  });

  final Widget child;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final theme = AzmoonSazTheme.of(context);

    return Focus(
      canRequestFocus: false,
      descendantsAreFocusable: enabled,
      child: Builder(
        builder: (context) {
          final hasFocus = Focus.of(context).hasFocus;

          return AnimatedContainer(
            duration: theme.motion.fast,
            curve: theme.motion.easeOut,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(theme.radius.sm),
              boxShadow: hasFocus && enabled
                  ? const <BoxShadow>[
                      BoxShadow(
                        color: Color.fromRGBO(91, 141, 239, 0.15),
                        spreadRadius: 3,
                      ),
                    ]
                  : null,
            ),
            child: child,
          );
        },
      ),
    );
  }
}

InputDecoration azmoonSazFormInputDecoration({
  required AzmoonSazThemeData theme,
  required EdgeInsetsGeometry contentPadding,
  required String? placeholder,
  required bool hasError,
}) {
  final colors = theme.colors;
  final defaultBorder = azmoonSazFormInputBorder(
    theme: theme,
    color: hasError ? colors.terracotta : colors.cream2,
  );
  final focusedBorder = azmoonSazFormInputBorder(
    theme: theme,
    color: hasError ? colors.terracotta : colors.ai4,
  );

  return InputDecoration(
    isDense: true,
    filled: true,
    fillColor: colors.cream1,
    hintText: placeholder,
    hintStyle: TextStyle(color: colors.ink3, fontSize: 14),
    contentPadding: contentPadding,
    border: defaultBorder,
    enabledBorder: defaultBorder,
    disabledBorder: defaultBorder,
    focusedBorder: focusedBorder,
  );
}

OutlineInputBorder azmoonSazFormInputBorder({
  required AzmoonSazThemeData theme,
  required Color color,
}) {
  return OutlineInputBorder(
    borderRadius: BorderRadius.circular(theme.radius.sm),
    borderSide: BorderSide(color: color),
  );
}

TextStyle azmoonSazFormInputTextStyle({
  required AzmoonSazThemeData theme,
  required bool enabled,
  double? height,
}) {
  return TextStyle(
    color: enabled ? theme.colors.ink1 : theme.colors.ink3,
    fontSize: 14,
    height: height,
  );
}
