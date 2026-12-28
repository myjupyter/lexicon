import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../view_models/words_bloc.dart';

class WordSearch extends StatefulWidget {
  const WordSearch({super.key, required this.builder});

  final Widget Function(BuildContext context, Widget toggle, Widget? field)
  builder;

  @override
  State<WordSearch> createState() => _WordSearchState();
}

class _WordSearchState extends State<WordSearch> {
  final _query = TextEditingController();
  late final _focus = FocusNode()..addListener(_closeWhenLeftEmpty);
  bool _isOpen = false;

  bool get _isBlank => _query.text.trim().isEmpty;

  @override
  void dispose() {
    _focus.dispose();
    _query.dispose();
    super.dispose();
  }

  void _open() {
    if (_isOpen) {
      _focus.requestFocus();
    } else {
      setState(() => _isOpen = true);
    }
  }

  void _close() {
    _query.clear();
    _focus.unfocus();
    setState(() => _isOpen = false);
  }

  void _closeWhenLeftEmpty() {
    if (_isOpen && !_focus.hasFocus && _isBlank) _close();
  }

  void _search(String text) =>
      context.read<WordsBloc>().add(WordsSearchChanged(text));

  void _clear() {
    _search('');
    _close();
  }

  bool _wasReset(WordsState previous, WordsState current) =>
      previous is WordsLoaded &&
      current is WordsLoaded &&
      previous.query.isNotEmpty &&
      current.query.isEmpty;

  @override
  Widget build(BuildContext context) {
    return BlocListener<WordsBloc, WordsState>(
      listenWhen: _wasReset,
      listener: (context, state) {
        if (!_isBlank) _close();
      },
      child: widget.builder(
        context,
        TextFieldTapRegion(
          child: IconButton(
            tooltip: 'Search',
            icon: const Icon(Icons.search),
            onPressed: _open,
          ),
        ),
        _isOpen ? _field() : null,
      ),
    );
  }

  Widget _field() => Padding(
    padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
    child: TextField(
      controller: _query,
      focusNode: _focus,
      autofocus: true,
      autocorrect: false,
      textInputAction: TextInputAction.search,
      onChanged: _search,
      onTapOutside: (_) => _focus.unfocus(),
      decoration: InputDecoration(
        hintText: 'Search words',
        border: const OutlineInputBorder(),
        suffixIcon: IconButton(
          tooltip: 'Clear search',
          icon: const Icon(Icons.close),
          onPressed: _clear,
        ),
      ),
    ),
  );
}
