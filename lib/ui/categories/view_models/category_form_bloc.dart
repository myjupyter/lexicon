import 'package:flutter/foundation.dart' show immutable, listEquals;
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lexicon/data/repositories/category_repository.dart';
import 'package:lexicon/domain/models/category.dart';
import 'package:lexicon/domain/models/emoji_catalog.dart';
import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/domain/use_cases/emoji/suggest_emoji.dart';

sealed class CategoryFormEvent {
  const CategoryFormEvent();
}

final class CategoryFormStarted extends CategoryFormEvent {
  const CategoryFormStarted();
}

final class CategoryFormNameChanged extends CategoryFormEvent {
  const CategoryFormNameChanged(this.name);

  final String name;
}

final class CategoryFormEmojiChosen extends CategoryFormEvent {
  const CategoryFormEmojiChosen(this.emoji);

  final String? emoji;
}

final class CategoryFormSubmitted extends CategoryFormEvent {
  const CategoryFormSubmitted(this.name);

  final String name;
}

enum CategoryFormFailure { nameTaken, unexpected }

@immutable
class EmojiChoice {
  const EmojiChoice({
    this.offered = defaultEmoji,
    this.selected,
    this.suggestedFor,
  });

  static const defaultEmoji = ['📚', '🏠', '🍎'];

  final List<String> offered;
  final String? selected;
  final String? suggestedFor;

  @override
  bool operator ==(Object other) =>
      other is EmojiChoice &&
      listEquals(other.offered, offered) &&
      other.selected == selected &&
      other.suggestedFor == suggestedFor;

  @override
  int get hashCode =>
      Object.hash(Object.hashAll(offered), selected, suggestedFor);
}

@immutable
sealed class CategoryFormState {
  const CategoryFormState(this.emoji);

  final EmojiChoice emoji;

  Object get _fields => (runtimeType, emoji);

  @override
  bool operator ==(Object other) =>
      other is CategoryFormState && other._fields == _fields;

  @override
  int get hashCode => _fields.hashCode;
}

final class CategoryFormEditing extends CategoryFormState {
  const CategoryFormEditing([super.emoji = const EmojiChoice()]);
}

final class CategoryFormSaving extends CategoryFormState {
  const CategoryFormSaving([super.emoji = const EmojiChoice()]);
}

final class CategoryFormFailed extends CategoryFormState {
  const CategoryFormFailed(this.failure, [super.emoji = const EmojiChoice()]);

  final CategoryFormFailure failure;

  @override
  Object get _fields => (runtimeType, emoji, failure);
}

final class CategoryFormSaved extends CategoryFormState {
  const CategoryFormSaved(this.category, [super.emoji = const EmojiChoice()]);

  final Category category;

  @override
  Object get _fields => (runtimeType, emoji, category);
}

class CategoryFormBloc extends Bloc<CategoryFormEvent, CategoryFormState> {
  CategoryFormBloc({
    required this._categories,
    required this._catalog,
    required this._language,
    Category? edited,
    String initialName = '',
  }) : _editedId = edited?.id,
       _name = edited?.name ?? initialName,
       _selected = edited?.icon,
       _isManual = edited != null,
       super(CategoryFormEditing(EmojiChoice(selected: edited?.icon))) {
    on<CategoryFormStarted>(_onStarted);
    on<CategoryFormNameChanged>(_onNameChanged);
    on<CategoryFormEmojiChosen>(_onEmojiChosen);
    on<CategoryFormSubmitted>(_onSubmitted);
  }

  final CategoryRepository _categories;
  final EmojiCatalog _catalog;
  final Language _language;
  final String? _editedId;
  List<EmojiEntry> _entries = const [];
  String _name;
  String? _selected;
  bool _isManual;

  bool get _isLocked =>
      state is CategoryFormSaving || state is CategoryFormSaved;

  EmojiChoice _choice() {
    final suggestions = suggestEmoji(_name, _entries);
    if (!_isManual) _selected = suggestions.firstOrNull;
    final offered = suggestions.isEmpty
        ? EmojiChoice.defaultEmoji
        : suggestions;
    final selected = _selected;
    return EmojiChoice(
      offered: selected == null || offered.contains(selected)
          ? offered
          : [...offered.take(EmojiChoice.defaultEmoji.length - 1), selected],
      selected: selected,
      suggestedFor: suggestions.isEmpty ? null : _name.trim(),
    );
  }

  Future<void> _onStarted(
    CategoryFormStarted event,
    Emitter<CategoryFormState> emit,
  ) async {
    _entries = await _catalog.load();
    if (!_isLocked) emit(CategoryFormEditing(_choice()));
  }

  void _onNameChanged(
    CategoryFormNameChanged event,
    Emitter<CategoryFormState> emit,
  ) {
    if (_isLocked) return;
    _name = event.name;
    emit(CategoryFormEditing(_choice()));
  }

  void _onEmojiChosen(
    CategoryFormEmojiChosen event,
    Emitter<CategoryFormState> emit,
  ) {
    if (_isLocked) return;
    _isManual = true;
    _selected = event.emoji;
    emit(CategoryFormEditing(_choice()));
  }

  Future<void> _onSubmitted(
    CategoryFormSubmitted event,
    Emitter<CategoryFormState> emit,
  ) async {
    if (_isLocked || event.name.trim().isEmpty) return;
    final emoji = state.emoji;
    emit(CategoryFormSaving(emoji));
    try {
      final category = switch (_editedId) {
        null => await _categories.create(
          language: _language,
          name: event.name,
          icon: emoji.selected,
        ),
        final id => await _categories.edit(
          id,
          name: event.name,
          icon: emoji.selected,
        ),
      };
      emit(CategoryFormSaved(category, emoji));
    } on CategoryNameTaken {
      emit(CategoryFormFailed(CategoryFormFailure.nameTaken, emoji));
    } catch (error, stackTrace) {
      addError(error, stackTrace);
      emit(CategoryFormFailed(CategoryFormFailure.unexpected, emoji));
    }
  }
}
