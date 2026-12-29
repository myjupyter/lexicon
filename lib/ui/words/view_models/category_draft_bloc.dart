import 'package:flutter_bloc/flutter_bloc.dart';

sealed class CategoryDraftEvent {
  const CategoryDraftEvent();
}

final class CategoryDraftToggled extends CategoryDraftEvent {
  const CategoryDraftToggled(this.categoryId, {required this.isChosen});

  final String categoryId;
  final bool isChosen;
}

final class CategoryDraftCleared extends CategoryDraftEvent {
  const CategoryDraftCleared();
}

class CategoryDraftBloc extends Bloc<CategoryDraftEvent, Set<String>> {
  CategoryDraftBloc(super.applied) {
    on<CategoryDraftToggled>(
      (event, emit) => emit(
        event.isChosen
            ? {...state, event.categoryId}
            : state.difference({event.categoryId}),
      ),
    );
    on<CategoryDraftCleared>((event, emit) => emit(const {}));
  }
}
