import 'package:material_ui/material_ui.dart' show TextFormField;
import 'package:flutter/services.dart' show TextInputAction;
import 'package:flutter/widgets.dart';

import 'package:ui_kit/src/theme/ui_theme.dart';
import 'package:ui_kit/src/widgets/actions/ui_icon_button.dart';
import 'package:ui_kit/src/widgets/icons/ui_icon.dart';
import 'package:ui_kit/src/widgets/icons/ui_icon_kind.dart';
import 'package:ui_kit/src/widgets/forms/ui_form_field_frame.dart';

/// Generic visual-only search input.
///
/// Callers own search state, debounce policy, result rendering, and behavior.
final class UiSearchField extends StatefulWidget {
  const UiSearchField({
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
  State<UiSearchField> createState() => _UiSearchFieldState();
}

final class _UiSearchFieldState extends State<UiSearchField> {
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
  void didUpdateWidget(UiSearchField oldWidget) {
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
    final theme = UiTheme.of(context);
    final leadingContent =
        widget.leading ??
        UiIcon(kind: UiIconKind.search, size: 16, color: theme.colors.ink3);
    final clearButton = widget.enabled && _hasText
        ? UiIconButton(
            icon: UiIconKind.x,
            size: 24,
            tooltip: 'Clear search',
            onPressed: _clearSearch,
          )
        : null;
    final trailingContent = _UiSearchTrailing(
      clearButton: clearButton,
      trailing: widget.trailing,
    );
    final hasTrailingContent = clearButton != null || widget.trailing != null;
    final trailingInset = clearButton != null && widget.trailing != null
        ? 68.0
        : 40.0;

    return UiFormFocusFrame(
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
              context: context,
              theme: theme,
              enabled: widget.enabled,
            ),
            decoration: azmoonSazFormInputDecoration(
              theme: theme,
              contentPadding: EdgeInsetsDirectional.fromSTEB(
                40,
                11,
                hasTrailingContent ? trailingInset : 16,
                11,
              ),
              placeholder: widget.placeholder,
              hasError: false,
            ),
          ),
          PositionedDirectional(
            start: 14,
            top: 0,
            bottom: 0,
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: leadingContent,
            ),
          ),
          if (hasTrailingContent)
            PositionedDirectional(
              end: 12,
              top: 0,
              bottom: 0,
              child: Align(
                alignment: AlignmentDirectional.centerEnd,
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

final class _UiSearchTrailing extends StatelessWidget {
  const _UiSearchTrailing({required this.clearButton, required this.trailing});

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
