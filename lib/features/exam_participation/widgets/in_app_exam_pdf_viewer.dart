import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:pdfrx/pdfrx.dart';
import 'package:ui_kit/ui_kit.dart';

/// An expandable PDF dock that keeps the exam page mounted underneath it.
///
/// Keeping the viewer in the exam route means students can consult the
/// booklet without leaving the attempt or handing the app off to another
/// activity.
final class InAppExamPdfViewer extends StatefulWidget {
  const InAppExamPdfViewer({
    required this.bytes,
    required this.title,
    super.key,
  });

  final Uint8List bytes;
  final String title;

  @override
  State<InAppExamPdfViewer> createState() => _InAppExamPdfViewerState();
}

final class _InAppExamPdfViewerState extends State<InAppExamPdfViewer> {
  static const _collapsedSize = 0.14;
  static const _expandedSize = 1.0;

  final _sheetController = DraggableScrollableController();
  bool _expanded = true;
  bool _toggleQueued = false;

  @override
  void dispose() {
    _sheetController.dispose();
    super.dispose();
  }

  void _toggleSize() {
    if (!_sheetController.isAttached) {
      if (_toggleQueued) return;
      _toggleQueued = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _toggleQueued = false;
        if (mounted) _toggleSize();
      });
      return;
    }
    final target = _expanded ? _collapsedSize : _expandedSize;
    _sheetController.animateTo(
      target,
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = UiTheme.of(context);
    final textTheme = Theme.of(context).textTheme;
    return NotificationListener<DraggableScrollableNotification>(
      onNotification: (notification) {
        final expanded = notification.extent > 0.5;
        if (expanded != _expanded && mounted) {
          setState(() => _expanded = expanded);
        }
        return false;
      },
      child: DraggableScrollableSheet(
        controller: _sheetController,
        initialChildSize: _expandedSize,
        minChildSize: _collapsedSize,
        maxChildSize: _expandedSize,
        snap: true,
        snapSizes: const [_collapsedSize, _expandedSize],
        builder: (context, _) => DecoratedBox(
          decoration: BoxDecoration(
            color: theme.colors.cream0,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            boxShadow: [
              BoxShadow(
                color: theme.colors.ink0.withValues(alpha: 0.18),
                blurRadius: 24,
                offset: const Offset(0, -8),
              ),
            ],
          ),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 12, 4),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        widget.title,
                        style: textTheme.titleMedium?.copyWith(
                          color: theme.colors.ink0,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: _expanded
                          ? 'Minimize booklet'
                          : 'Expand booklet',
                      onPressed: _toggleSize,
                      icon: UiIcon(
                        kind: _expanded ? UiIconKind.down : UiIconKind.up,
                        size: 22,
                        color: theme.colors.ink1,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: PdfViewer.data(
                  widget.bytes,
                  sourceName: 'exam-booklet.pdf',
                  params: const PdfViewerParams(
                    scrollPhysics: ClampingScrollPhysics(),
                    textSelectionParams: PdfTextSelectionParams(enabled: false),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
