import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'package:lexicon/ui/categories/widgets/category_window.dart';
import 'package:lexicon/ui/words/view_models/category_draft_bloc.dart';
import 'package:lexicon/ui/words/view_models/words_bloc.dart';

class CategoryFilterWindow extends StatelessWidget {
  const CategoryFilterWindow({super.key});

  static Future<void> show(BuildContext context) async {
    final words = context.read<WordsBloc>();
    final state = words.state;
    if (state is! WordsLoaded) return;
    await showCategoryWindow(
      context,
      language: words.language,
      child: MultiBlocProvider(
        providers: [
          BlocProvider.value(value: words),
          BlocProvider(
            create: (_) => CategoryDraftBloc({
              for (final category in state.tags) category.id,
            }),
          ),
        ],
        child: const CategoryFilterWindow(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final words = context.read<WordsBloc>();
    final draft = context.read<CategoryDraftBloc>();
    return BlocBuilder<WordsBloc, WordsState>(
      builder: (context, state) => BlocBuilder<CategoryDraftBloc, Set<String>>(
        builder: (context, chosen) => CategoryWindow(
          selected: chosen,
          onToggle: (id, isChosen) =>
              draft.add(CategoryDraftToggled(id, isChosen: isChosen)),
          allWords: (
            count: state is WordsLoaded ? state.totalCount : 0,
            onSelected: () => draft.add(const CategoryDraftCleared()),
          ),
          onClear:
              chosen.isEmpty && (state is! WordsLoaded || state.tags.isEmpty)
              ? null
              : () {
                  words.add(const WordsFilterCleared());
                  Navigator.pop(context);
                },
          confirmLabel: 'Show words',
          onConfirm: () => words.add(WordsFilterApplied(chosen)),
        ),
      ),
    );
  }
}
