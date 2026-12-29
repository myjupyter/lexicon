import 'package:material_ui/material_ui.dart';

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
    final theme = Theme.of(context);
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                spacing: 8,
                children: [
                  Image.asset(
                    'assets/images/empty_words_${theme.brightness.name}.png',
                    width: _illustrationWidth,
                    height: _illustrationWidth * 0.8,
                    excludeFromSemantics: true,
                  ),
                  Text(
                    _title,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    _line,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  if (onShowAll case final onShowAll?)
                    TextButton(
                      onPressed: onShowAll,
                      child: const Text('Show all words'),
                    ),
                  if (onShowAny case final onShowAny?)
                    TextButton(
                      onPressed: onShowAny,
                      child: const Text('Show words with any tag'),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
