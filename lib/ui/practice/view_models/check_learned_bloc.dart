import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lexicon/domain/use_cases/practice/practice.dart';

sealed class CheckLearnedEvent {
  const CheckLearnedEvent();
}

final class CheckLearnedRequested extends CheckLearnedEvent {
  const CheckLearnedRequested();
}

final class CheckLearnedSelected extends CheckLearnedEvent {
  const CheckLearnedSelected(this.days);

  final int? days;
}

@immutable
class CheckLearnedState {
  const CheckLearnedState({this.days});

  final int? days;

  @override
  bool operator ==(Object other) =>
      other is CheckLearnedState && other.days == days;

  @override
  int get hashCode => days.hashCode;
}

class CheckLearnedBloc extends Bloc<CheckLearnedEvent, CheckLearnedState> {
  CheckLearnedBloc({required this._practice})
    : super(const CheckLearnedState()) {
    on<CheckLearnedRequested>(
      (event, emit) async =>
          emit(CheckLearnedState(days: await _practice.checkLearnedDays())),
    );
    on<CheckLearnedSelected>((event, emit) async {
      emit(CheckLearnedState(days: event.days));
      await _practice.saveCheckLearnedDays(event.days);
    });
  }

  final Practice _practice;
}
