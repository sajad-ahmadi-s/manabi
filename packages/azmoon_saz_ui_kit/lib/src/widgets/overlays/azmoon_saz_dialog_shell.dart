import 'dart:ui' show ImageFilter;

import 'package:flutter/widgets.dart';

import '../../theme/azmoon_saz_theme.dart';
import '../../theme/azmoon_saz_theme_data.dart';
import '../icons/azmoon_saz_icon.dart';
import '../icons/azmoon_saz_icon_kind.dart';

final class AzmoonSazDialogShell extends StatelessWidget {
  const AzmoonSazDialogShell({
    super.key,
    this.title,
    this.message,
    this.content,
    this.leading,
    this.trailing,
    this.onClose,
    this.actions = const <Widget>[],
    this.maxWidth,
  });

  final String? title;
  final String? message;
  final Widget? content;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onClose;
  final List<Widget> actions;
  final double? maxWidth;

  @override
  Widget build(BuildContext context) {
    final closeAction = onClose;
    final headerTrailing =
        trailing ??
        (closeAction == null
            ? null
            : _AzmoonSazDialogCloseButton(onPressed: closeAction));

    return Stack(
      children: <Widget>[
        const Positioned.fill(child: _AzmoonSazDialogScrim()),
        Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxWidth ?? 440),
              child: SizedBox(
                width: double.infinity,
                child: _AzmoonSazDialogPanel(
                  title: title,
                  message: message,
                  content: content,
                  leading: leading,
                  trailing: headerTrailing,
                  actions: actions,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

final class _AzmoonSazDialogScrim extends StatelessWidget {
  const _AzmoonSazDialogScrim();

  @override
  Widget build(BuildContext context) {
    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 3, sigmaY: 3),
      child: const DecoratedBox(
        decoration: BoxDecoration(color: Color.fromRGBO(20, 20, 30, 0.32)),
      ),
    );
  }
}

final class _AzmoonSazDialogPanel extends StatelessWidget {
  const _AzmoonSazDialogPanel({
    required this.title,
    required this.message,
    required this.content,
    required this.leading,
    required this.trailing,
    required this.actions,
  });

  final String? title;
  final String? message;
  final Widget? content;
  final Widget? leading;
  final Widget? trailing;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final theme = _azmoonSazDialogTheme(context);
    final hasHeader =
        title != null || message != null || leading != null || trailing != null;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colors.cream1,
        borderRadius: BorderRadius.circular(theme.radius.xl),
        boxShadow: theme.elevation.shadow3,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(theme.radius.xl),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              if (hasHeader)
                _AzmoonSazDialogHeader(
                  title: title,
                  message: message,
                  leading: leading,
                  trailing: trailing,
                ),
              if (content != null)
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: DefaultTextStyle(
                    style: TextStyle(
                      color: theme.colors.ink1,
                      fontSize: 14,
                      height: 1.55,
                    ),
                    child: content!,
                  ),
                ),
              if (actions.isNotEmpty) _AzmoonSazDialogActions(actions: actions),
            ],
          ),
        ),
      ),
    );
  }
}

final class _AzmoonSazDialogHeader extends StatelessWidget {
  const _AzmoonSazDialogHeader({
    required this.title,
    required this.message,
    required this.leading,
    required this.trailing,
  });

  final String? title;
  final String? message;
  final Widget? leading;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = _azmoonSazDialogTheme(context);

    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: theme.colors.cream2)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            ?leading,
            if (leading != null) const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  if (title != null)
                    Text(
                      title!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: theme.colors.ink0,
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  if (title != null && message != null)
                    const SizedBox(height: 6),
                  if (message != null)
                    Text(
                      message!,
                      style: TextStyle(
                        color: theme.colors.ink3,
                        fontSize: 13.5,
                        height: 1.45,
                      ),
                    ),
                ],
              ),
            ),
            if (trailing != null) const SizedBox(width: 12),
            ?trailing,
          ],
        ),
      ),
    );
  }
}

final class _AzmoonSazDialogActions extends StatelessWidget {
  const _AzmoonSazDialogActions({required this.actions});

  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final theme = _azmoonSazDialogTheme(context);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colors.cream0,
        border: Border(top: BorderSide(color: theme.colors.cream2)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
        child: Align(
          alignment: Alignment.centerRight,
          child: Wrap(
            alignment: WrapAlignment.end,
            spacing: 10,
            runSpacing: 10,
            children: actions,
          ),
        ),
      ),
    );
  }
}

final class _AzmoonSazDialogCloseButton extends StatelessWidget {
  const _AzmoonSazDialogCloseButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = _azmoonSazDialogTheme(context);

    return Semantics(
      button: true,
      label: 'Close dialog',
      child: FocusableActionDetector(
        mouseCursor: SystemMouseCursors.click,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onPressed,
          child: SizedBox.square(
            dimension: 30,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: theme.colors.cream0,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: AzmoonSazIcon(
                  kind: AzmoonSazIconKind.x,
                  size: 15,
                  stroke: 2,
                  color: theme.colors.ink2,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

AzmoonSazThemeData _azmoonSazDialogTheme(BuildContext context) {
  return AzmoonSazTheme.maybeOf(context) ?? AzmoonSazThemeData.paper();
}
