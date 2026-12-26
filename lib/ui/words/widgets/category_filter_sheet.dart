import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../categories/widgets/categories_screen.dart';
import '../../categories/widgets/category_dialog.dart';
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

  void _showAllWords(BuildContext context) {
    context.read<WordsBloc>().add(const WordsFilterCleared());
    Navigator.pop(context);
  }

  void _editCategories(BuildContext context) => Navigator.pushReplacement(
    context,
    CategoriesScreen.route(context.read<WordsBloc>().language),
  );

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<WordsBloc, WordsState>(
      builder: (context, state) {
        if (state is! WordsLoaded) return const SizedBox.shrink();
        return CategorySheet(
          onAdd: () => CategoryDialog.show(
            context,
            language: context.read<WordsBloc>().language,
          ),
          actions: [
            TextButton(
              onPressed: () => _editCategories(context),
              child: const Text('Edit'),
            ),
          ],
          categories: state.categories,
          leading: [
            ListTile(
              leading: Visibility.maintain(
                visible: state.filters.isEmpty,
                child: const Icon(Icons.check),
              ),
              title: const Text('All words'),
              trailing: Text('${state.totalCount}'),
              selected: state.filters.isEmpty,
              onTap: () => _showAllWords(context),
            ),
          ],
          itemBuilder: (context, category) => CheckboxListTile(
            controlAffinity: ListTileControlAffinity.leading,
            title: Text(category.label),
            secondary: Text('${state.wordCounts[category.id]}'),
            value: state.filters.contains(category),
            onChanged: (_) =>
                context.read<WordsBloc>().add(WordsFilterToggled(category.id)),
          ),
        );
      },
    );
  }
}
