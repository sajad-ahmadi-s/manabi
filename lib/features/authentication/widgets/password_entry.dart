import 'package:manabi/app/widgets/app_icon_button.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';
import 'package:manabi/app/l10n/app_localizations.dart';

final class PasswordEntry extends StatefulWidget {
  const PasswordEntry({
    required this.label,
    required this.controller,
    required this.enabled,
    this.newPassword = false,
    this.onSubmit,
    super.key,
  });

  final String label;
  final TextEditingController controller;
  final bool enabled;
  final bool newPassword;
  final VoidCallback? onSubmit;

  @override
  State<PasswordEntry> createState() => _PasswordEntryState();
}

final class _PasswordEntryState extends State<PasswordEntry> {
  bool _hidden = true;
  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    return UiTextEntry(
      label: widget.label,
      controller: widget.controller,
      enabled: widget.enabled,
      obscureText: _hidden,
      maxLines: 1,
      autocorrect: false,
      enableSuggestions: false,
      autofillHints: [
        widget.newPassword ? AutofillHints.newPassword : AutofillHints.password,
      ],
      textInputAction: widget.onSubmit == null
          ? TextInputAction.next
          : TextInputAction.done,
      onSubmitted: widget.onSubmit == null ? null : (_) => widget.onSubmit!(),
      leadingIcon: UiIconKind.lock,
      suffix: AppIconButton(
        tooltip: _hidden ? text.showPassword : text.hidePassword,
        onPressed: widget.enabled
            ? () => setState(() => _hidden = !_hidden)
            : null,
        icon: _hidden ? UiIconKind.eye : UiIconKind.eyeOff,
        iconSize: 18,
      ),
    );
  }
}
