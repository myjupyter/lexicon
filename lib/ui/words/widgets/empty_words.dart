import 'package:material_ui/material_ui.dart';

class EmptyWords extends StatelessWidget {
  const EmptyWords.library({super.key})
    : categoryCount = 0,
      matchEvery = false,
      onShowAll = null;

  const EmptyWords.categories({
    super.key,
    required this.categoryCount,
    required this.matchEvery,
    required VoidCallback this.onShowAll,
  });

  static const _illustrationWidth = 280.0;

  final int categoryCount;
  final bool matchEvery;
  final VoidCallback? onShowAll;

  String get _title => switch (categoryCount) {
    0 => 'No words yet',
    1 => 'No words yet in the category',
    _ when matchEvery => 'No words yet in all of these categories',
    _ => 'No words yet in these categories',
  };

  String get _line => categoryCount == 0
      ? 'Add your first word to start.'
      : 'Choose another category or show all.';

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
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
