import 'package:flutter/material.dart' show TextFormField;
import 'package:flutter/services.dart' show TextInputAction;
import 'package:flutter/widgets.dart';

import '../../theme/azmoon_saz_theme.dart';
import '../actions/azmoon_saz_icon_button.dart';
import '../icons/azmoon_saz_icon.dart';
import '../icons/azmoon_saz_icon_kind.dart';
import 'azmoon_saz_form_field_frame.dart';

/// Generic visual-only search input.
///
/// Callers own search state, debounce policy, result rendering, and behavior.
final class AzmoonSazSearchField extends StatefulWidget {
  const AzmoonSazSearchField({
    super.key,
    this.controller,
    this.focusNode,
    this.placeholder = 'Search',
    this.onChanged,
    this.onSubmitted,
    this.onClear,
    this.enabled = true,
    this.autofocus = false,
    this.leading,
    this.trailing,
  });

  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String placeholder;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onClear;
  final bool enabled;
  final bool autofocus;
  final Widget? leading;
  final Widget? trailing;

  @override
  State<AzmoonSazSearchField> createState() => _AzmoonSazSearchFieldState();
}

final class _AzmoonSazSearchFieldState extends State<AzmoonSazSearchField> {
  late final TextEditingController _ownedController;
  late bool _hasText;

  TextEditingController get _controller {
    return widget.controller ?? _ownedController;
  }

  @override
  void initState() {
    super.initState();
    _ownedController = TextEditingController();
    _hasText = _controller.text.isNotEmpty;
    _controller.addListener(_handleControllerChanged);
  }

  @override
  void didUpdateWidget(AzmoonSazSearchField oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.controller == widget.controller) {
      return;
    }

    (oldWidget.controller ?? _ownedController).removeListener(
      _handleControllerChanged,
    );
    _hasText = _controller.text.isNotEmpty;
    _controller.addListener(_handleControllerChanged);
  }

  @override
  void dispose() {
    _controller.removeListener(_handleControllerChanged);
    _ownedController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = AzmoonSazTheme.of(context);
    final leadingContent =
        widget.leading ??
        AzmoonSazIcon(
          kind: AzmoonSazIconKind.search,
          size: 16,
          color: theme.colors.ink3,
        );
    final clearButton = widget.enabled && _hasText
        ? AzmoonSazIconButton(
            icon: AzmoonSazIconKind.x,
            size: 24,
            tooltip: 'Clear search',
            onPressed: _clearSearch,
          )
        : null;
    final trailingContent = _AzmoonSazSearchTrailing(
      clearButton: clearButton,
      trailing: widget.trailing,
    );
    final hasTrailingContent = clearButton != null || widget.trailing != null;
    final trailingInset = clearButton != null && widget.trailing != null
        ? 68.0
        : 40.0;

    return AzmoonSazFormFocusFrame(
      enabled: widget.enabled,
      child: Stack(
        children: <Widget>[
          TextFormField(
            controller: _controller,
            enabled: widget.enabled,
            autofocus: widget.autofocus,
            focusNode: widget.focusNode,
            textInputAction: TextInputAction.search,
            onChanged: widget.enabled ? widget.onChanged : null,
            onFieldSubmitted: widget.enabled ? widget.onSubmitted : null,
            cursorColor: theme.colors.ai4,
            style: azmoonSazFormInputTextStyle(
              theme: theme,
              enabled: widget.enabled,
            ),
            decoration: azmoonSazFormInputDecoration(
              theme: theme,
              contentPadding: EdgeInsets.fromLTRB(
                40,
                11,
                hasTrailingContent ? trailingInset : 16,
                11,
              ),
              placeholder: widget.placeholder,
              hasError: false,
            ),
          ),
          Positioned(
            left: 14,
            top: 0,
            bottom: 0,
            child: Align(
              alignment: Alignment.centerLeft,
              child: leadingContent,
            ),
          ),
          if (hasTrailingContent)
            Positioned(
              right: 12,
              top: 0,
              bottom: 0,
              child: Align(
                alignment: Alignment.centerRight,
                child: trailingContent,
              ),
            ),
        ],
      ),
    );
  }

  void _handleControllerChanged() {
    final nextHasText = _controller.text.isNotEmpty;
    if (_hasText == nextHasText) {
      return;
    }

    setState(() {
      _hasText = nextHasText;
    });
  }

  void _clearSearch() {
    if (!widget.enabled) {
      return;
    }

    _controller.clear();
    widget.onChanged?.call('');
    widget.onClear?.call();
  }
}

final class _AzmoonSazSearchTrailing extends StatelessWidget {
  const _AzmoonSazSearchTrailing({
    required this.clearButton,
    required this.trailing,
  });

  final Widget? clearButton;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    if (clearButton == null && trailing == null) {
      return const SizedBox.shrink();
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        ?clearButton,
        if (clearButton != null && trailing != null) const SizedBox(width: 6),
        ?trailing,
      ],
    );
  }
}
