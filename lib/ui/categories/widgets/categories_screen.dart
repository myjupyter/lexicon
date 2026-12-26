import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../data/repositories/category_repository.dart';
import '../../../domain/models/category.dart';
import '../view_models/categories_bloc.dart';
import 'category_dialog.dart';

class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  static Route<void> route() => MaterialPageRoute(
    builder: (context) => BlocProvider(
      create: (context) =>
          CategoriesBloc(context.read<CategoryRepository>())
            ..add(const CategoriesRequested()),
      child: const CategoriesScreen(),
    ),
  );

  Future<void> _confirmDeletion(
    BuildContext context,
    Category category,
    int wordCount,
  ) async {
    final bloc = context.read<CategoriesBloc>();
    final isConfirmed = await showDialog<bool>(
      context: context,
      builder: (_) => _DeleteDialog(category: category, wordCount: wordCount),
    );
    if ((isConfirmed ?? false) && !bloc.isClosed) {
      bloc.add(CategoryDeletionConfirmed(category.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Categories')),
      body: BlocBuilder<CategoriesBloc, CategoriesState>(
        builder: (context, state) => switch (state) {
          CategoriesLoading() => const Center(
            child: CircularProgressIndicator(),
          ),
          CategoriesLoaded(categories: []) => const Center(
            child: Text('No categories yet'),
          ),
          CategoriesLoaded(:final categories, :final wordCounts) =>
            ListView.builder(
              padding: const EdgeInsets.only(bottom: 88),
              itemCount: categories.length,
              itemBuilder: (context, index) {
                final category = categories[index];
                final wordCount = wordCounts[category.id]!;
                return ListTile(
                  title: Text(category.label),
                  subtitle: Text(_wordsText(wordCount)),
                  onTap: () => CategoryDialog.show(context, edited: category),
                  trailing: IconButton(
                    tooltip: 'Delete ${category.name}',
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () =>
                        _confirmDeletion(context, category, wordCount),
                  ),
                );
              },
            ),
        },
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'New category',
        onPressed: () => CategoryDialog.show(context),
        child: const Icon(Icons.add),
      ),
    );
  }
}

String _wordsText(int count) => count == 1 ? '1 word' : '$count words';

class _DeleteDialog extends StatelessWidget {
  const _DeleteDialog({required this.category, required this.wordCount});

  final Category category;
  final int wordCount;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Delete “${category.label}”?'),
      content: Text(
        '${_wordsText(wordCount)} '
        '${wordCount == 1 ? 'has' : 'have'} this category. '
        'No words will be deleted.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Delete'),
        ),
      ],
    );
  }
}
