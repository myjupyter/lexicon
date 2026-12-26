import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../data/repositories/category_repository.dart';
import '../../../domain/models/category.dart';
import '../../../domain/models/language.dart';
import '../../core/adaptive_modal.dart';
import '../view_models/categories_bloc.dart';
import 'category_dialog.dart';
import 'category_search.dart';

class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  static Route<void> route(BuildContext context, Language language) =>
      adaptiveScreenRoute(
        context,
        builder: (context) => BlocProvider(
          create: (context) => CategoriesBloc(
            context.read<CategoryRepository>(),
            language: language,
          )..add(const CategoriesRequested()),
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
    return BlocBuilder<CategoriesBloc, CategoriesState>(
      builder: (context, state) {
        final (categories, wordCounts) = switch (state) {
          CategoriesLoading() => (const <Category>[], const <String, int>{}),
          CategoriesLoaded(:final categories, :final wordCounts) => (
            categories,
            wordCounts,
          ),
        };
        return CategorySearch(
          categories: categories,
          padding: const EdgeInsets.only(bottom: 88),
          itemBuilder: (context, category) {
            final wordCount = wordCounts[category.id]!;
            return ListTile(
              title: Text(category.label),
              subtitle: Text(_wordsText(wordCount)),
              onTap: () => CategoryDialog.show(
                context,
                language: context.read<CategoriesBloc>().language,
                edited: category,
              ),
              trailing: IconButton(
                tooltip: 'Delete ${category.name}',
                icon: const Icon(Icons.delete_outline),
                onPressed: () => _confirmDeletion(context, category, wordCount),
              ),
            );
          },
          builder: (context, searchToggle, list) => Scaffold(
            appBar: AppBar(
              leading: isDesktop ? const CloseButton() : null,
              title: const Text('Categories'),
              actions: [?searchToggle],
            ),
            body: switch (state) {
              CategoriesLoading() => const Center(
                child: CircularProgressIndicator(),
              ),
              CategoriesLoaded(categories: []) => const Center(
                child: Text('No categories yet'),
              ),
              CategoriesLoaded() => list,
            },
            floatingActionButton: FloatingActionButton(
              tooltip: 'New category',
              onPressed: () => CategoryDialog.show(
                context,
                language: context.read<CategoriesBloc>().language,
              ),
              child: const Icon(Icons.add),
            ),
          ),
        );
      },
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
