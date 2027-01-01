import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

final _activeToast = Expando<VoidCallback>();

/// Place feedback above the navigator so it survives a completed exam or dialog.
void showAppToast(
  BuildContext context,
  String message, {
  UiFeedbackTone tone = UiFeedbackTone.success,
  String? actionLabel,
  VoidCallback? onAction,
}) {
  final overlay = Navigator.of(context).overlay!;
  _activeToast[overlay]?.call();
  late final OverlayEntry entry;
  void dismiss() {
    if (_activeToast[overlay] != dismiss) return;
    _activeToast[overlay] = null;
    entry.remove();
    entry.dispose();
  }

  final theme = UiTheme.of(context);
  entry = OverlayEntry(
    builder: (context) => _Toast(
      dismiss: dismiss,
      persistent:
          onAction != null && MediaQuery.accessibleNavigationOf(context),
      child: UiTheme(
        data: UiTheme.maybeOf(context) ?? theme,
        child: UiToastShell(
          title: message,
          tone: tone,
          onClose: dismiss,
          actionLabel: actionLabel,
          onAction: onAction == null
              ? null
              : () {
                  dismiss();
                  onAction();
                },
        ),
      ),
    ),
  );
  _activeToast[overlay] = dismiss;
  overlay.insert(entry);
}

final class _Toast extends StatefulWidget {
  const _Toast({
    required this.dismiss,
    required this.persistent,
    required this.child,
  });
  final VoidCallback dismiss;
  final bool persistent;
  final Widget child;
  @override
  State<_Toast> createState() => _ToastState();
}

final class _ToastState extends State<_Toast> {
  Timer? _timer;
  @override
  void initState() {
    super.initState();
    if (!widget.persistent) {
      _timer = Timer(const Duration(seconds: 4), widget.dismiss);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SafeArea(
    minimum: const EdgeInsets.all(16),
    child: Align(
      alignment: Alignment.topCenter,
      child: Padding(
        padding: const EdgeInsets.only(top: kToolbarHeight + 8),
        child: TweenAnimationBuilder<double>(
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 210),
          tween: Tween(begin: 0, end: 1),
          curve: Curves.easeOutCubic,
          builder: (context, t, child) => Opacity(
            opacity: t,
            child: Transform.translate(
              offset: Offset(0, 12 * (t - 1)),
              child: child,
            ),
          ),
          child: Semantics(
            liveRegion: true,
            child: Material(
              type: MaterialType.transparency,
              child: widget.child,
            ),
          ),
        ),
      ),
    ),
  );
}
