import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lexicon/domain/models/emoji_catalog.dart';

sealed class EmojiListEvent {
  const EmojiListEvent();
}

final class EmojiListRequested extends EmojiListEvent {
  const EmojiListRequested();
}

final class EmojiListQueryChanged extends EmojiListEvent {
  const EmojiListQueryChanged(this.query);

  final String query;
}

class EmojiListBloc extends Bloc<EmojiListEvent, List<String>?> {
  EmojiListBloc(this._catalog) : super(null) {
    on<EmojiListRequested>(_onRequested);
    on<EmojiListQueryChanged>(_onQueryChanged);
  }

  final EmojiCatalog _catalog;
  List<EmojiEntry>? _ordered;
  String _query = '';

  Future<void> _onRequested(
    EmojiListRequested event,
    Emitter<List<String>?> emit,
  ) async {
    final entries = await _catalog.load();
    final byGlyph = {for (final entry in entries) entry.glyph: entry};
    _ordered = [
      for (final glyph in featuredEmoji) ?byGlyph[glyph],
      for (final entry in entries)
        if (!featuredEmoji.contains(entry.glyph)) entry,
    ];
    _emitMatches(emit);
  }

  void _onQueryChanged(
    EmojiListQueryChanged event,
    Emitter<List<String>?> emit,
  ) {
    _query = event.query.trim();
    _emitMatches(emit);
  }

  void _emitMatches(Emitter<List<String>?> emit) {
    final ordered = _ordered;
    if (ordered == null) return;
    emit([
      for (final entry in ordered)
        if (_query.isEmpty || entry.glyph == _query || entry.matches(_query))
          entry.glyph,
    ]);
  }
}
