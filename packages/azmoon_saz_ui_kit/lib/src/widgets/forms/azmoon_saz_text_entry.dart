import 'package:flutter/material.dart' show TextFormField;
import 'package:flutter/services.dart' show TextInputAction;
import 'package:flutter/widgets.dart';

import '../../theme/azmoon_saz_theme.dart';
import '../icons/azmoon_saz_icon.dart';
import '../icons/azmoon_saz_icon_kind.dart';
import 'azmoon_saz_form_field_frame.dart';

final class AzmoonSazTextEntry extends StatelessWidget {
  const AzmoonSazTextEntry({
    super.key,
    this.label,
    this.hint,
    this.error,
    this.placeholder,
    this.initialValue,
    this.controller,
    this.onChanged,
    this.onSubmitted,
    this.enabled = true,
    this.leadingIcon,
    this.prefix,
    this.suffix,
    this.keyboardType,
    this.textInputAction,
    this.focusNode,
    this.obscureText = false,
    this.autofillHints,
  }) : assert(
         controller == null || initialValue == null,
         'Use either controller or initialValue, not both.',
       ),
       assert(
         leadingIcon == null || prefix == null,
         'Use either leadingIcon or prefix, not both.',
       );

  final String? label;
  final String? hint;
  final String? error;
  final String? placeholder;
  final String? initialValue;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final bool enabled;
  final AzmoonSazIconKind? leadingIcon;
  final Widget? prefix;
  final Widget? suffix;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final FocusNode? focusNode;
  final bool obscureText;
  final Iterable<String>? autofillHints;

  @override
  Widget build(BuildContext context) {
    final field = _AzmoonSazTextEntryField(
      initialValue: initialValue,
      controller: controller,
      placeholder: placeholder,
      hasError: error != null,
      enabled: enabled,
      leadingIcon: leadingIcon,
      prefix: prefix,
      suffix: suffix,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      focusNode: focusNode,
      obscureText: obscureText,
      autofillHints: autofillHints,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
    );

    return AzmoonSazFormFieldFrame(
      label: label,
      hint: hint,
      error: error,
      child: AzmoonSazFormFocusFrame(enabled: enabled, child: field),
    );
  }
}

final class _AzmoonSazTextEntryField extends StatelessWidget {
  const _AzmoonSazTextEntryField({
    required this.hasError,
    required this.enabled,
    this.initialValue,
    this.controller,
    this.placeholder,
    this.leadingIcon,
    this.prefix,
    this.suffix,
    this.keyboardType,
    this.textInputAction,
    this.focusNode,
    this.obscureText = false,
    this.autofillHints,
    this.onChanged,
    this.onSubmitted,
  });

  final String? initialValue;
  final TextEditingController? controller;
  final String? placeholder;
  final bool hasError;
  final bool enabled;
  final AzmoonSazIconKind? leadingIcon;
  final Widget? prefix;
  final Widget? suffix;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final FocusNode? focusNode;
  final bool obscureText;
  final Iterable<String>? autofillHints;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    final theme = AzmoonSazTheme.of(context);
    final leadingContent =
        prefix ??
        (leadingIcon == null
            ? null
            : AzmoonSazIcon(
                kind: leadingIcon!,
                size: 16,
                color: theme.colors.ink3,
              ));
    final contentPadding = EdgeInsets.fromLTRB(
      leadingContent == null ? 16 : 40,
      11,
      suffix == null ? 16 : 40,
      11,
    );

    return Stack(
      children: <Widget>[
        TextFormField(
          controller: controller,
          initialValue: controller == null ? initialValue : null,
          enabled: enabled,
          onChanged: enabled ? onChanged : null,
          onFieldSubmitted: enabled ? onSubmitted : null,
          keyboardType: keyboardType,
          textInputAction: textInputAction,
          focusNode: focusNode,
          obscureText: obscureText,
          autofillHints: autofillHints,
          cursorColor: theme.colors.ai4,
          style: azmoonSazFormInputTextStyle(theme: theme, enabled: enabled),
          decoration: azmoonSazFormInputDecoration(
            theme: theme,
            contentPadding: contentPadding,
            placeholder: placeholder,
            hasError: hasError,
          ),
        ),
        if (leadingContent != null)
          Positioned(
            left: 14,
            top: 0,
            bottom: 0,
            child: Align(
              alignment: Alignment.centerLeft,
              child: leadingContent,
            ),
          ),
        if (suffix != null)
          Positioned(
            right: 14,
            top: 0,
            bottom: 0,
            child: Align(alignment: Alignment.centerRight, child: suffix),
          ),
      ],
    );
  }
}
