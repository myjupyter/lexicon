import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../view_models/word_categories_bloc.dart';
import 'word_categories_window.dart';

class WordCategoriesRow extends StatelessWidget {
  const WordCategoriesRow({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<WordCategoriesBloc, WordCategoriesState>(
      builder: (context, state) => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          spacing: 8,
          children: [
            const _CategoriesButton(),
            for (final category in state.assigned)
              _CategoryChip(category.label),
          ],
        ),
      ),
    );
  }
}

const _shape = RoundedRectangleBorder(
  borderRadius: BorderRadius.all(Radius.circular(8)),
);

class _CategoriesButton extends StatelessWidget {
  const _CategoriesButton();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return IconButton.filledTonal(
      tooltip: 'Categories',
      style: IconButton.styleFrom(
        backgroundColor: colors.secondaryContainer,
        foregroundColor: colors.accentText,
        fixedSize: const Size(44, 32),
        minimumSize: const Size(44, 32),
        padding: EdgeInsets.zero,
        shape: _shape,
      ),
      iconSize: 20,
      icon: const Icon(Icons.new_label_outlined),
      onPressed: () => WordCategoriesWindow.show(context),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Chip(
      label: Text(label),
      labelStyle: theme.textTheme.labelLarge?.copyWith(
        fontWeight: FontWeight.w800,
      ),
      backgroundColor: Colors.transparent,
      side: BorderSide(color: theme.colorScheme.outline),
      shape: _shape,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
  }
}
