import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../categories/widgets/categories_screen.dart';
import '../../categories/widgets/category_dialog.dart';
import '../../categories/widgets/category_search_list.dart';
import '../../categories/widgets/category_sheet.dart';
import '../view_models/words_bloc.dart';

class CategoryFilterSheet extends StatelessWidget {
  const CategoryFilterSheet({super.key});

  static Future<void> show(BuildContext context) {
    final bloc = context.read<WordsBloc>();
    return showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) =>
          BlocProvider.value(value: bloc, child: const CategoryFilterSheet()),
    );
  }

  void _choose(BuildContext context, String? categoryId) {
    context.read<WordsBloc>().add(WordsFilterChosen(categoryId));
    Navigator.pop(context);
  }

  void _editCategories(BuildContext context) =>
      Navigator.pushReplacement(context, CategoriesScreen.route());

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<WordsBloc, WordsState>(
      builder: (context, state) {
        if (state is! WordsLoaded) return const SizedBox.shrink();
        return CategorySheet(
          onCreate: () => CategoryDialog.show(context),
          header: ListTile(
            title: Text('Show', style: Theme.of(context).textTheme.titleMedium),
            trailing: TextButton(
              onPressed: () => _editCategories(context),
              child: const Text('Edit'),
            ),
          ),
          list: CategorySearchList(
            categories: state.categories,
            leading: [
              _FilterTile(
                label: 'All words',
                wordCount: state.totalCount,
                isChosen: state.filter == null,
                onTap: () => _choose(context, null),
              ),
            ],
            itemBuilder: (context, category) => _FilterTile(
              label: category.label,
              wordCount: state.wordCounts[category.id]!,
              isChosen: state.filter?.id == category.id,
              onTap: () => _choose(context, category.id),
            ),
          ),
        );
      },
    );
  }
}

class _FilterTile extends StatelessWidget {
  const _FilterTile({
    required this.label,
    required this.wordCount,
    required this.isChosen,
    required this.onTap,
  });

  final String label;
  final int wordCount;
  final bool isChosen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Visibility.maintain(
        visible: isChosen,
        child: const Icon(Icons.check),
      ),
      title: Text(label),
      trailing: Text('$wordCount'),
      selected: isChosen,
      onTap: onTap,
    );
  }
}
