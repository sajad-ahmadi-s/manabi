import 'package:manabi/app/widgets/app_icon_button.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

import 'dart:typed_data';

import 'package:manabi/app/l10n/app_localizations.dart';
import 'package:manabi/features/exam_participation/logic/attempt_rules.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pdfrx/pdfrx.dart';
import 'package:ui_kit/ui_kit.dart';

final class AttemptTimer extends StatelessWidget {
  const AttemptTimer({required this.remaining, super.key});
  final Duration remaining;
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final expired = remaining == Duration.zero;
    final low = !expired && remaining <= const Duration(minutes: 1);
    return Semantics(
      label: AppLocalizations.of(context)!.timeRemainingLabel,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: expired
              ? colors.errorContainer
              : low
              ? colors.tertiaryContainer
              : colors.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(30),
        ),
        child: Text(
          countdownLabel(remaining),
          textDirection: TextDirection.ltr,
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: expired
                ? colors.onErrorContainer
                : low
                ? colors.onTertiaryContainer
                : colors.onSurface,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ),
    );
  }
}

/// An expandable PDF dock that keeps the exam page mounted underneath it.
///
/// Keeping the viewer in the exam route means students can consult the
/// booklet without leaving the attempt or handing the app off to another
/// activity.
final class InAppExamPdfViewer extends StatefulWidget {
  const InAppExamPdfViewer({
    required this.visible,
    required this.child,
    required this.title,
    required this.onClose,
    this.bytes,
    this.issue,
    this.onRetry,
    this.loading = false,
    super.key,
  });

  final bool visible;
  final Widget child;
  final Uint8List? bytes;
  final BookletIssue? issue;
  final VoidCallback? onRetry;
  final String title;
  final VoidCallback onClose;
  final bool loading;

  @override
  State<InAppExamPdfViewer> createState() => _InAppExamPdfViewerState();
}

final class _InAppExamPdfViewerState extends State<InAppExamPdfViewer> {
  bool _expanded = true;
  late bool _opened = widget.visible;

  // The web PDF worker needs a JS-compatible buffer. Keep the immutable
  // attempt bytes intact and reuse the copy across countdown rebuilds.
  Uint8List? _webBuffer;
  @override
  void didUpdateWidget(InAppExamPdfViewer oldWidget) {
    super.didUpdateWidget(oldWidget);
    _opened = _opened || widget.visible;
    if (widget.visible && !oldWidget.visible) _expanded = true;
    if (!identical(oldWidget.bytes, widget.bytes)) _webBuffer = null;
  }

  Uint8List get _viewerBytes {
    if (!kIsWeb) return widget.bytes!;
    return _webBuffer ??= Uint8List.fromList(widget.bytes!);
  }

  void _toggleSize() {
    setState(() => _expanded = !_expanded);
  }

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    final theme = UiTheme.of(context);
    final textTheme = Theme.of(context).textTheme;
    const headerHeight = 64.0;
    final media = MediaQuery.of(context);
    final inset = media.padding.bottom;
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 280);
    final header = SizedBox(
      height: headerHeight,
      child: Row(
        children: [
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              widget.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textTheme.titleMedium,
            ),
          ),
          AppIconButton(
            tooltip: _expanded ? text.minimizeBooklet : text.expandBooklet,
            onPressed: _toggleSize,
            icon: _expanded ? UiIconKind.down : UiIconKind.up,
            iconSize: 22,
          ),
          AppIconButton(
            tooltip: text.closeBooklet,
            onPressed: widget.onClose,
            icon: UiIconKind.x,
            iconSize: 22,
          ),
        ],
      ),
    );
    return PopScope(
      canPop: !widget.visible,
      onPopInvokedWithResult: (popped, _) {
        if (!popped && widget.visible) widget.onClose();
      },
      child: LayoutBuilder(
        builder: (context, bounds) {
          final wide = bounds.maxWidth >= 980;
          final split = wide && widget.visible && _expanded;
          final minimized = widget.visible && !_expanded;
          final covered = !wide && widget.visible && _expanded;
          final width = wide ? bounds.maxWidth * .52 : bounds.maxWidth;
          final minimizedTop = (bounds.maxHeight - headerHeight - inset).clamp(
            0.0,
            bounds.maxHeight,
          );
          final top = !widget.visible
              ? bounds.maxHeight
              : _expanded
              ? 0.0
              : minimizedTop;
          return Stack(
            fit: StackFit.expand,
            children: [
              TweenAnimationBuilder<EdgeInsetsGeometry>(
                duration: duration,
                curve: Curves.easeOutCubic,
                tween: EdgeInsetsGeometryTween(
                  end: EdgeInsetsDirectional.only(
                    end: split ? width : 0,
                    bottom: minimized ? headerHeight + inset : 0,
                  ),
                ),
                child: ExcludeFocus(
                  excluding: covered,
                  child: ExcludeSemantics(
                    excluding: covered,
                    child: widget.child,
                  ),
                ),
                builder: (context, padding, child) {
                  // Transfer the home indicator inset gradually as the dock moves.
                  final bottom = padding
                      .resolve(Directionality.of(context))
                      .bottom;
                  return Padding(
                    padding: padding,
                    child: MediaQuery(
                      data: media.copyWith(
                        padding: media.padding.copyWith(
                          bottom: (inset - bottom).clamp(0.0, inset),
                        ),
                      ),
                      child: child!,
                    ),
                  );
                },
              ),
              if (_opened)
                PositionedDirectional(
                  end: 0,
                  top: 0,
                  bottom: 0,
                  width: width,
                  child: ClipRect(
                    child: TweenAnimationBuilder<double>(
                      duration: duration,
                      curve: Curves.easeInOutCubic,
                      tween: Tween(begin: bounds.maxHeight, end: top),
                      child: SafeArea(
                        top: false,
                        child: widget.bytes == null
                            ? Center(
                                child: widget.loading
                                    ? const CircularProgressIndicator()
                                    : _BookletError(
                                        issue: widget.issue,
                                        onRetry: widget.onRetry,
                                      ),
                              )
                            : PdfViewer.data(
                                _viewerBytes,
                                sourceName:
                                    'exam-booklet-${identityHashCode(widget.bytes)}.pdf',
                                params: PdfViewerParams(
                                  errorBannerBuilder: (_, _, _, _) =>
                                      _BookletError(
                                        issue: BookletIssue.invalid,
                                        onRetry: widget.onRetry,
                                      ),
                                  scrollPhysics: const ClampingScrollPhysics(),
                                  textSelectionParams:
                                      const PdfTextSelectionParams(
                                        enabled: false,
                                      ),
                                ),
                              ),
                      ),
                      builder: (context, offset, child) => Offstage(
                        offstage: !widget.visible && offset >= bounds.maxHeight,
                        child: IgnorePointer(
                          ignoring: !widget.visible,
                          child: Transform.translate(
                            offset: Offset(0, offset),
                            child: Material(
                              color: theme.colors.cream1,
                              elevation: 4,
                              child: Column(
                                children: [
                                  SafeArea(
                                    top: false,
                                    bottom: false,
                                    child: header,
                                  ),
                                  Expanded(
                                    child: Offstage(
                                      offstage:
                                          !_expanded && offset >= minimizedTop,
                                      child: child,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

final class _BookletError extends StatelessWidget {
  const _BookletError({required this.issue, required this.onRetry});
  final BookletIssue? issue;
  final VoidCallback? onRetry;
  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    final label = switch (issue) {
      BookletIssue.denied => text.bookletDenied,
      BookletIssue.invalid => text.bookletInvalid,
      BookletIssue.missing => text.bookletMissing,
      _ => text.bookletUnavailable,
    };
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(label, textAlign: TextAlign.center),
            if (onRetry != null)
              UiAction.quiet(onPressed: onRetry, label: text.retry),
          ],
        ),
      ),
    );
  }
}
