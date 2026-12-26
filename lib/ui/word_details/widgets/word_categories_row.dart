import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../view_models/word_categories_bloc.dart';
import 'word_categories_sheet.dart';

class WordCategoriesRow extends StatelessWidget {
  const WordCategoriesRow({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<WordCategoriesBloc, WordCategoriesState>(
      builder: (context, state) => Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          ActionChip(
            avatar: Icon(
              Icons.label_outline,
              color: Theme.of(context).colorScheme.error,
            ),
            label: const Text('Categories'),
            onPressed: () => WordCategoriesSheet.show(context),
          ),
          for (final category in state.assigned)
            Chip(label: Text(category.label)),
        ],
      ),
    );
  }
}
