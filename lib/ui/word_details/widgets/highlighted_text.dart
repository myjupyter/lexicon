import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

import '../../../domain/models/source_context.dart';

class HighlightedText extends StatefulWidget {
  const HighlightedText(
    this.text, {
    super.key,
    required this.spans,
    this.style,
  });

  final String text;
  final List<WordSpan> spans;
  final TextStyle? style;

  @override
  State<HighlightedText> createState() => _HighlightedTextState();
}

class _HighlightedTextState extends State<HighlightedText> {
  final _textKey = GlobalKey();

  List<InlineSpan> _inlineSpans(Color highlightedColor) {
    final highlighted = TextStyle(
      fontWeight: FontWeight.w800,
      color: highlightedColor,
    );
    var end = 0;
    final result = <InlineSpan>[];
    for (final span in widget.spans) {
      result
        ..add(TextSpan(text: widget.text.substring(end, span.start)))
        ..add(
          TextSpan(
            text: widget.text.substring(span.start, span.end),
            style: highlighted,
          ),
        );
      end = span.end;
    }
    return result..add(TextSpan(text: widget.text.substring(end)));
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _HighlightPainter(
        textKey: _textKey,
        spans: widget.spans,
        color: colors.primary,
      ),
      child: Text.rich(
        TextSpan(children: _inlineSpans(colors.onPrimary)),
        key: _textKey,
        style: widget.style,
      ),
    );
  }
}

class _HighlightPainter extends CustomPainter {
  const _HighlightPainter({
    required this.textKey,
    required this.spans,
    required this.color,
  });

  static const _overhang = EdgeInsets.symmetric(horizontal: 2, vertical: 1);
  static const _radius = Radius.circular(6);

  final GlobalKey textKey;
  final List<WordSpan> spans;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paragraph = textKey.currentContext?.findRenderObject();
    if (paragraph is! RenderParagraph) return;
    final fill = Paint()..color = color;
    for (final span in spans) {
      final selection = TextSelection(
        baseOffset: span.start,
        extentOffset: span.end,
      );
      for (final box in paragraph.getBoxesForSelection(selection)) {
        final rect = _overhang.inflateRect(box.toRect());
        canvas.drawRRect(RRect.fromRectAndRadius(rect, _radius), fill);
      }
    }
  }

  @override
  bool shouldRepaint(_HighlightPainter oldDelegate) => true;
}
