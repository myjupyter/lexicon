import 'package:material_ui/material_ui.dart';

import '../../../domain/models/text_tokens.dart';
import '../../core/theme.dart';

const _shortTextLength = 120;
const _whitespace = r'\s';

class SelectableWords extends StatelessWidget {
  const SelectableWords({
    super.key,
    required this.text,
    required this.tokens,
    required this.marked,
    required this.open,
    required this.onTap,
  });

  final String text;
  final List<TextToken> tokens;

  /// The words of the finished items.
  final Set<int> marked;

  /// The words of the expression still being collected.
  final Set<int> open;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final size = text.length <= _shortTextLength
        ? _WordSize.large
        : _WordSize.regular;
    final style = Theme.of(context).textTheme.bodyLarge!.copyWith(
      fontSize: size.fontSize,
      fontWeight: FontWeight.w700,
      letterSpacing: 0,
    );
    final spans = <InlineSpan>[];
    var end = 0;
    for (final (index, chunk) in _chunks().indexed) {
      spans
        ..add(TextSpan(text: text.substring(end, chunk.start)))
        ..add(
          WidgetSpan(
            alignment: PlaceholderAlignment.baseline,
            baseline: TextBaseline.alphabetic,
            child: _Word(
              text.substring(chunk.start, chunk.end),
              style: style.copyWith(height: 1.35),
              size: size,
              isMarked: marked.contains(index),
              isOpen: open.contains(index),
              onTap: () => onTap(index),
            ),
          ),
        );
      end = chunk.end;
    }
    spans.add(TextSpan(text: text.substring(end)));
    return Text.rich(
      TextSpan(children: spans),
      style: style.copyWith(height: size.lineHeight),
    );
  }

  /// Each word with the punctuation that touches it, so none of it wraps alone.
  List<({int start, int end})> _chunks() {
    final space = RegExp(_whitespace);
    var end = 0;
    return [
      for (final (index, token) in tokens.indexed)
        () {
          var start = token.span.start;
          while (start > end && !space.hasMatch(text[start - 1])) {
            start--;
          }
          final limit = index + 1 < tokens.length
              ? tokens[index + 1].span.start
              : text.length;
          end = token.span.end;
          while (end < limit && !space.hasMatch(text[end])) {
            end++;
          }
          return (start: start, end: end);
        }(),
    ];
  }
}

enum _WordSize {
  regular(fontSize: 18, lineHeight: 1.9, padding: Size(2.5, 3), radius: 6),
  large(fontSize: 22, lineHeight: 2.1, padding: Size(8, 5), radius: 10);

  const _WordSize({
    required this.fontSize,
    required this.lineHeight,
    required this.padding,
    required this.radius,
  });

  final double fontSize;
  final double lineHeight;
  final Size padding;
  final double radius;
}

class _Word extends StatelessWidget {
  const _Word(
    this.text, {
    required this.style,
    required this.size,
    required this.isMarked,
    required this.isOpen,
    required this.onTap,
  });

  final String text;
  final TextStyle style;
  final _WordSize size;
  final bool isMarked;
  final bool isOpen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final (background, foreground) = isOpen
        ? (colors.primary, colors.onPrimary)
        : isMarked
        ? (colors.markedWord, colors.onMarkedWord)
        : (null, colors.onSurface);
    return Semantics(
      button: true,
      selected: isMarked || isOpen,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: size.padding.width,
            vertical: size.padding.height,
          ),
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(size.radius),
          ),
          child: Text(
            text,
            style: style.copyWith(color: foreground),
            textScaler: TextScaler.noScaling,
          ),
        ),
      ),
    );
  }
}
