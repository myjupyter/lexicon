import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

import '../../../domain/models/text_tokens.dart';

class SelectableWords extends StatefulWidget {
  const SelectableWords({
    super.key,
    required this.text,
    required this.tokens,
    required this.selected,
    required this.onTap,
  });

  final String text;
  final List<TextToken> tokens;
  final Set<int> selected;
  final ValueChanged<int> onTap;

  @override
  State<SelectableWords> createState() => _SelectableWordsState();
}

class _SelectableWordsState extends State<SelectableWords> {
  late final _recognizers = [
    for (var index = 0; index < widget.tokens.length; index++)
      TapGestureRecognizer()..onTap = () => widget.onTap(index),
  ];

  @override
  void dispose() {
    for (final recognizer in _recognizers) {
      recognizer.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final selectedStyle = TextStyle(
      color: theme.colorScheme.onPrimaryContainer,
      backgroundColor: theme.colorScheme.primaryContainer,
    );
    var end = 0;
    final spans = <InlineSpan>[];
    for (final (index, token) in widget.tokens.indexed) {
      spans
        ..add(TextSpan(text: widget.text.substring(end, token.span.start)))
        ..add(
          TextSpan(
            text: token.text,
            style: widget.selected.contains(index) ? selectedStyle : null,
            recognizer: _recognizers[index],
          ),
        );
      end = token.span.end;
    }
    spans.add(TextSpan(text: widget.text.substring(end)));
    return Text.rich(
      TextSpan(children: spans),
      style: theme.textTheme.titleLarge?.copyWith(height: 1.8),
    );
  }
}
