import 'dart:math';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'package:lexicon/domain/models/word.dart';
import 'package:lexicon/ui/core/window_width.dart';
import 'package:lexicon/ui/words/view_models/words_bloc.dart';
import 'package:lexicon/ui/words/widgets/word_tile.dart';

class WordList extends StatelessWidget {
  const WordList({
    super.key,
    required this.words,
    required this.hasMore,
    required this.onWordTap,
    this.query = '',
  });

  static const _minCardWidth = 260.0;
  static const _gap = 12.0;
  static const _spaceForAddButton = 88.0;

  final List<SavedWord> words;
  final bool hasMore;
  final ValueChanged<SavedWord> onWordTap;
  final String query;

  @override
  Widget build(BuildContext context) {
    final isWide = isWideWindow(context);
    final side = isWide ? 32.0 : 16.0;
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = isWide
            ? max(
                1,
                (constraints.maxWidth - 2 * side + _gap) ~/
                    (_minCardWidth + _gap),
              )
            : 1;
        final rows = (words.length / columns).ceil();
        return ListView.builder(
          padding: EdgeInsets.fromLTRB(side, 4, side, _spaceForAddButton),
          itemCount: rows + (hasMore ? 1 : 0),
          itemBuilder: (context, row) => row == rows
              ? _NextPageLoader(key: ValueKey(words.length))
              : Padding(
                  padding: const EdgeInsets.only(bottom: _gap),
                  child: _row(row * columns, columns),
                ),
        );
      },
    );
  }

  Widget _row(int first, int columns) => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: _gap,
      children: [
        for (var index = first; index < first + columns; index++)
          Expanded(
            child: index < words.length
                ? WordTile(
                    saved: words[index],
                    query: query,
                    onTap: () => onWordTap(words[index]),
                  )
                : const SizedBox.shrink(),
          ),
      ],
    ),
  );
}

class _NextPageLoader extends StatefulWidget {
  const _NextPageLoader({super.key});

  @override
  State<_NextPageLoader> createState() => _NextPageLoaderState();
}

class _NextPageLoaderState extends State<_NextPageLoader> {
  @override
  void initState() {
    super.initState();
    context.read<WordsBloc>().add(const WordsNextPageRequested());
  }

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(16),
      child: Center(child: CircularProgressIndicator()),
    );
  }
}
