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
    required this.title,
    required this.onClose,
    this.bytes,
    this.loading = false,
    super.key,
  });

  final Uint8List? bytes;
  final String title;
  final VoidCallback onClose;
  final bool loading;

  @override
  State<InAppExamPdfViewer> createState() => _InAppExamPdfViewerState();
}

final class _InAppExamPdfViewerState extends State<InAppExamPdfViewer> {
  bool _expanded = true;

  void _toggleSize() {
    setState(() => _expanded = !_expanded);
  }

  @override
  Widget build(BuildContext context) {
    final theme = UiTheme.of(context);
    final textTheme = Theme.of(context).textTheme;
    return LayoutBuilder(
      builder: (context, constraints) => Align(
        alignment: Alignment.bottomCenter,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
          width: constraints.maxWidth,
          height: _expanded ? constraints.maxHeight : 88,
          decoration: BoxDecoration(
            color: theme.colors.cream0,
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
                padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 8, 4),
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
                    IconButton(
                      tooltip: 'Close booklet',
                      onPressed: widget.onClose,
                      icon: UiIcon(
                        kind: UiIconKind.x,
                        size: 22,
                        color: theme.colors.ink1,
                      ),
                    ),
                  ],
                ),
              ),
              if (_expanded)
                Expanded(
                  child: widget.bytes == null
                      ? Center(
                          child: widget.loading
                              ? const CircularProgressIndicator()
                              : const Text('Unable to load booklet'),
                        )
                      : PdfViewer.data(
                          widget.bytes!,
                          sourceName: 'exam-booklet.pdf',
                          params: const PdfViewerParams(
                            scrollPhysics: ClampingScrollPhysics(),
                            textSelectionParams: PdfTextSelectionParams(
                              enabled: false,
                            ),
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
