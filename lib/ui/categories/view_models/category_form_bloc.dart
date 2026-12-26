import 'package:flutter/foundation.dart' show immutable;
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/repositories/category_repository.dart';
import '../../../domain/models/category.dart';
import '../../../domain/models/language.dart';

sealed class CategoryFormEvent {
  const CategoryFormEvent();
}

final class CategoryFormSubmitted extends CategoryFormEvent {
  const CategoryFormSubmitted({required this.name, required this.icon});

  final String name;
  final String icon;
}

final class CategoryFormNameChanged extends CategoryFormEvent {
  const CategoryFormNameChanged();
}

enum CategoryFormFailure { nameTaken, unexpected }

@immutable
sealed class CategoryFormState {
  const CategoryFormState();

  Object get _fields => runtimeType;

  @override
  bool operator ==(Object other) =>
      other is CategoryFormState && other._fields == _fields;

  @override
  int get hashCode => _fields.hashCode;
}

final class CategoryFormEditing extends CategoryFormState {
  const CategoryFormEditing();
}

final class CategoryFormSaving extends CategoryFormState {
  const CategoryFormSaving();
}

final class CategoryFormFailed extends CategoryFormState {
  const CategoryFormFailed(this.failure);

  final CategoryFormFailure failure;

  @override
  Object get _fields => (runtimeType, failure);
}

final class CategoryFormSaved extends CategoryFormState {
  const CategoryFormSaved(this.category);

  final Category category;

  @override
  Object get _fields => (runtimeType, category);
}

class CategoryFormBloc extends Bloc<CategoryFormEvent, CategoryFormState> {
  CategoryFormBloc({
    required this._categories,
    required this._language,
    this._editedId,
  }) : super(const CategoryFormEditing()) {
    on<CategoryFormSubmitted>(_onSubmitted);
    on<CategoryFormNameChanged>(_onNameChanged);
  }

  final CategoryRepository _categories;
  final Language _language;
  final String? _editedId;

  bool get _isLocked =>
      state is CategoryFormSaving || state is CategoryFormSaved;

  void _onNameChanged(
    CategoryFormNameChanged event,
    Emitter<CategoryFormState> emit,
  ) {
    if (!_isLocked) emit(const CategoryFormEditing());
  }

  Future<void> _onSubmitted(
    CategoryFormSubmitted event,
    Emitter<CategoryFormState> emit,
  ) async {
    if (_isLocked || event.name.trim().isEmpty) return;
    emit(const CategoryFormSaving());
    try {
      final category = switch (_editedId) {
        null => await _categories.create(
          language: _language,
          name: event.name,
          icon: event.icon,
        ),
        final id => await _categories.edit(
          id,
          name: event.name,
          icon: event.icon,
        ),
      };
      emit(CategoryFormSaved(category));
    } on CategoryNameTaken {
      emit(const CategoryFormFailed(CategoryFormFailure.nameTaken));
    } catch (error, stackTrace) {
      addError(error, stackTrace);
      emit(const CategoryFormFailed(CategoryFormFailure.unexpected));
    }
  }
}
