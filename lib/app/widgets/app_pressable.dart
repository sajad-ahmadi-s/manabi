import 'package:flutter/widgets.dart';

enum AppPressableVariant { control, surface, subtle }

final class AppPressable extends StatefulWidget {
  const AppPressable({
    required this.child,
    super.key,
    this.onTap,
    this.variant = AppPressableVariant.control,
    this.semanticLabel,
  });

  final Widget child;
  final VoidCallback? onTap;
  final AppPressableVariant variant;
  final String? semanticLabel;

  @override
  State<AppPressable> createState() => _AppPressableState();
}

final class _AppPressableState extends State<AppPressable> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final active = widget.onTap != null;
    final scale = switch (widget.variant) {
      AppPressableVariant.control => .94,
      AppPressableVariant.surface => .985,
      AppPressableVariant.subtle => .99,
    };
    final opacity = switch (widget.variant) {
      AppPressableVariant.control => .78,
      AppPressableVariant.surface => .86,
      AppPressableVariant.subtle => .92,
    };
    return Semantics(
      button: active,
      enabled: active,
      label: widget.semanticLabel,
      child: Listener(
        onPointerDown: active ? (_) => setState(() => _pressed = true) : null,
        onPointerUp: active ? (_) => setState(() => _pressed = false) : null,
        onPointerCancel: active
            ? (_) => setState(() => _pressed = false)
            : null,
        child: GestureDetector(
          onTap: widget.onTap,
          child: AnimatedScale(
            scale: _pressed ? scale : 1,
            duration: const Duration(milliseconds: 160),
            curve: Curves.easeOut,
            child: AnimatedOpacity(
              opacity: _pressed ? opacity : 1,
              duration: const Duration(milliseconds: 160),
              curve: Curves.easeOut,
              child: widget.child,
            ),
          ),
        ),
      ),
    );
  }
}
