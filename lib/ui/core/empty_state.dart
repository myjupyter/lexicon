import 'package:material_ui/material_ui.dart';

import 'package:lexicon/ui/core/theme.dart';

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.title,
    this.message,
    this.illustration,
    this.actions = const [],
    this.fitsContent = false,
  });

  final String title;
  final String? message;
  final Widget? illustration;
  final List<Widget> actions;
  final bool fitsContent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      heightFactor: fitsContent ? 1 : null,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 8,
          children: [
            ?illustration,
            Text(title, textAlign: TextAlign.center, style: theme.sectionStyle),
            if (message case final message?)
              Text(
                message,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            if (actions.isNotEmpty) const SizedBox.shrink(),
            ...actions,
          ],
        ),
      ),
    );
  }
}
