import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../categories/widgets/category_dialog.dart';
import '../../categories/widgets/category_search_list.dart';
import '../../categories/widgets/category_sheet.dart';
import '../view_models/word_categories_bloc.dart';

class WordCategoriesSheet extends StatelessWidget {
  const WordCategoriesSheet({super.key});

  static Future<void> show(BuildContext context) {
    final bloc = context.read<WordCategoriesBloc>();
    return showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) =>
          BlocProvider.value(value: bloc, child: const WordCategoriesSheet()),
    );
  }

  Future<void> _createCategory(BuildContext context) async {
    final bloc = context.read<WordCategoriesBloc>();
    final category = await CategoryDialog.show(context);
    if (category != null && !bloc.isClosed) {
      bloc.add(WordCategoryToggled(category.id, isAssigned: true));
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<WordCategoriesBloc, WordCategoriesState>(
      builder: (context, state) => CategorySheet(
        title: 'Categories',
        onAdd: () => _createCategory(context),
        list: CategorySearchList(
          categories: state.categories,
          itemBuilder: (context, category) => CheckboxListTile(
            title: Text(category.label),
            value: state.assignedIds.contains(category.id),
            onChanged: (isAssigned) => context.read<WordCategoriesBloc>().add(
              WordCategoryToggled(category.id, isAssigned: isAssigned!),
            ),
          ),
        ),
      ),
    );
  }
}
