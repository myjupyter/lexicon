import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'package:lexicon/ui/core/search_field.dart';
import 'package:lexicon/ui/core/theme.dart';
import 'package:lexicon/ui/core/window_width.dart';
import 'package:lexicon/ui/words/view_models/words_bloc.dart';

class WordSearch extends StatefulWidget {
  const WordSearch({
    super.key,
    required this.title,
    required this.isEnabled,
    required this.builder,
  });

  final Widget title;
  final bool isEnabled;
  final Widget Function(BuildContext context, PreferredSizeWidget appBar)
  builder;

  @override
  State<WordSearch> createState() => _WordSearchState();
}

class _WordSearchState extends State<WordSearch> {
  static const _wideFieldWidth = 576.0;

  final _query = TextEditingController();
  final _focus = FocusNode();
  bool _isOpen = false;

  @override
  void dispose() {
    _focus.dispose();
    _query.dispose();
    super.dispose();
  }

  void _open() => setState(() => _isOpen = true);

  void _close() {
    _query.clear();
    _focus.unfocus();
    setState(() => _isOpen = false);
  }

  void _search(String text) {
    if (!isWideWindow(context)) _isOpen = true;
    context.read<WordsBloc>().add(WordsSearchChanged(text));
  }

  void _leave() {
    context.read<WordsBloc>().add(const WordsSearchChanged(''));
    _close();
  }

  void _leaveIfEmpty() {
    if (_query.text.trim().isEmpty) _leave();
  }

  bool _wasReset(WordsState previous, WordsState current) =>
      previous is WordsLoaded &&
      current is WordsLoaded &&
      previous.query.isNotEmpty &&
      current.query.isEmpty;

  @override
  Widget build(BuildContext context) {
    final isWide = isWideWindow(context);
    return BlocListener<WordsBloc, WordsState>(
      listenWhen: _wasReset,
      listener: (context, state) {
        if (_query.text.trim().isNotEmpty) _close();
      },
      child: ValueListenableBuilder(
        valueListenable: _query,
        builder: (context, value, _) {
          final isReplaced =
              !isWide && widget.isEnabled && (_isOpen || value.text.isNotEmpty);
          return PopScope(
            canPop: !isReplaced,
            onPopInvokedWithResult: (didPop, _) {
              if (!didPop) _leave();
            },
            child: widget.builder(
              context,
              isReplaced ? _searchBar() : _titleBar(isWide),
            ),
          );
        },
      ),
    );
  }

  PreferredSizeWidget _searchBar() => AppBar(
    automaticallyImplyLeading: false,
    centerTitle: false,
    title: _field(
      autofocus: _isOpen,
      onTapOutside: _leaveIfEmpty,
      leading: IconButton(
        tooltip: 'Back',
        icon: const BackButtonIcon(),
        onPressed: _leave,
      ),
    ),
  );

  PreferredSizeWidget _titleBar(bool isWide) {
    if (isWide && widget.isEnabled) return _wideBar();
    return AppBar(
      centerTitle: false,
      title: widget.title,
      actions: [
        if (widget.isEnabled)
          IconButton(
            tooltip: 'Search',
            icon: const Icon(Icons.search),
            onPressed: _open,
          ),
      ],
    );
  }

  PreferredSizeWidget _wideBar() => AppBar(
    automaticallyImplyLeading: false,
    centerTitle: false,
    titleSpacing: 0,
    title: SizedBox(
      height: pageToolbarHeight,
      child: NavigationToolbar(
        middleSpacing: 24,
        leading: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              width: kToolbarHeight,
              child: Center(child: DrawerButton()),
            ),
            const SizedBox(width: NavigationToolbar.kMiddleSpacing),
            widget.title,
          ],
        ),
        middle: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _wideFieldWidth),
          child: _field(height: 48, leading: const Icon(Icons.search)),
        ),
      ),
    ),
  );

  Widget _field({
    required Widget leading,
    bool autofocus = false,
    double height = 56,
    VoidCallback? onTapOutside,
  }) => SearchField(
    controller: _query,
    focusNode: _focus,
    hint: 'Search words',
    autofocus: autofocus,
    height: height,
    leading: leading,
    onChanged: _search,
    onTapOutside: onTapOutside,
  );
}
