import 'package:material_ui/material_ui.dart';

import 'package:lexicon/ui/core/empty_state.dart';

class EmptyWords extends StatelessWidget {
  const EmptyWords.library({super.key})
    : categoryCount = 0,
      tagNames = const [],
      onShowAll = null,
      onShowAny = null;

  const EmptyWords.categories({
    super.key,
    required this.categoryCount,
    required VoidCallback this.onShowAll,
  }) : tagNames = const [],
       onShowAny = null;

  const EmptyWords.everyTag({
    super.key,
    required this.tagNames,
    required VoidCallback this.onShowAny,
  }) : categoryCount = 0,
       onShowAll = null;

  static const _illustrationWidth = 280.0;

  final int categoryCount;
  final List<String> tagNames;
  final VoidCallback? onShowAll;
  final VoidCallback? onShowAny;

  bool get _requiresEveryTag => tagNames.isNotEmpty;

  String get _title => switch (categoryCount) {
    _ when _requiresEveryTag => 'No words with every tag',
    0 => 'No words yet',
    1 => 'No words yet in the category',
    _ => 'No words yet in these categories',
  };

  String get _line {
    if (tagNames case [...final others, final last] when others.isNotEmpty) {
      final quantifier = tagNames.length == 2 ? 'both' : 'all of';
      return 'No word is tagged $quantifier ${others.join(', ')} and $last.';
    }
    return categoryCount == 0
        ? 'Add your first word to start.'
        : 'Choose another category or show all.';
  }

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    return EmptyState(
      illustration: Image.asset(
        'assets/images/empty_words_${brightness.name}.png',
        width: _illustrationWidth,
        height: _illustrationWidth * 0.8,
        excludeFromSemantics: true,
      ),
      title: _title,
      message: _line,
      actions: [
        if (onShowAll case final onShowAll?)
          TextButton(onPressed: onShowAll, child: const Text('Show all words')),
        if (onShowAny case final onShowAny?)
          TextButton(
            onPressed: onShowAny,
            child: const Text('Show words with any tag'),
          ),
      ],
    );
  }
}
