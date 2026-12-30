import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'package:lexicon/ui/categories/widgets/category_window.dart';
import 'package:lexicon/ui/word_details/view_models/word_categories_bloc.dart';

class WordCategoriesWindow extends StatelessWidget {
  const WordCategoriesWindow({super.key});

  static Future<void> show(BuildContext context) {
    final bloc = context.read<WordCategoriesBloc>();
    return showCategoryWindow(
      context,
      language: bloc.language,
      child: BlocProvider.value(
        value: bloc,
        child: const WordCategoriesWindow(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<WordCategoriesBloc>();
    void assign(String categoryId, bool isAssigned) {
      if (bloc.isClosed) return;
      bloc.add(WordCategoryToggled(categoryId, isAssigned: isAssigned));
    }

    return BlocBuilder<WordCategoriesBloc, WordCategoriesState>(
      builder: (context, state) => CategoryWindow(
        selected: state.assignedIds,
        onToggle: assign,
        onCreated: (category) => assign(category.id, true),
        confirmLabel: 'Done',
        onConfirm: () {},
      ),
    );
  }
}
