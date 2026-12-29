import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/repositories/settings_repository.dart';
import '../../../domain/models/language.dart';
import '../../../domain/models/pipeline.dart';
import '../../../domain/models/text_tokens.dart';
import '../../../domain/use_cases/context/text_translator.dart';
import '../../../domain/use_cases/word_queue.dart';

sealed class FromTextEvent {
  const FromTextEvent();
}

final class FromTextConfirmed extends FromTextEvent {
  const FromTextConfirmed(this.text);

  final String text;
}

final class FromTextBackRequested extends FromTextEvent {
  const FromTextBackRequested();
}

final class FromTextTranslationRetried extends FromTextEvent {
  const FromTextTranslationRetried();
}

final class FromTextWordTapped extends FromTextEvent {
  const FromTextWordTapped(this.tokenIndex);

  final int tokenIndex;
}

final class FromTextExpressionModeToggled extends FromTextEvent {
  const FromTextExpressionModeToggled();
}

final class FromTextSelectionRemoved extends FromTextEvent {
  const FromTextSelectionRemoved(this.itemIndex);

  final int itemIndex;
}

final class FromTextSaveRequested extends FromTextEvent {
  const FromTextSaveRequested();
}

enum FromTextProblem { expressionTooLong, saveFailed }

@immutable
sealed class FromTextState {
  const FromTextState();
}

final class FromTextEntering extends FromTextState {
  const FromTextEntering();

  @override
  bool operator ==(Object other) => other is FromTextEntering;

  @override
  int get hashCode => (FromTextEntering).hashCode;
}

final class FromTextSelecting extends FromTextState {
  const FromTextSelecting({
    required this.text,
    required this.tokens,
    this.translation,
    this.items = const [],
    this.isExpressionMode = false,
    this.openItem,
    this.isSaving = false,
    this.problem,
  });

  final String text;
  final List<TextToken> tokens;
  final TextTranslation? translation;
  final List<Set<int>> items;
  final bool isExpressionMode;
  final int? openItem;
  final bool isSaving;
  final FromTextProblem? problem;

  Set<int> get selectedTokens => {for (final item in items) ...item};

  List<SelectedExpression> get expressions => [
    for (final item in items) expressionOf(item),
  ];

  SelectedExpression expressionOf(Set<int> item) =>
      SelectedExpression.of([for (final index in item) tokens[index]]);

  FromTextSelecting withTranslation(TextTranslation? translation) =>
      FromTextSelecting(
        text: text,
        tokens: tokens,
        translation: translation,
        items: items,
        isExpressionMode: isExpressionMode,
        openItem: openItem,
        isSaving: isSaving,
        problem: problem,
      );

  FromTextSelecting withSelection({
    required List<Set<int>> items,
    required bool isExpressionMode,
    int? openItem,
    bool isSaving = false,
    FromTextProblem? problem,
  }) => FromTextSelecting(
    text: text,
    tokens: tokens,
    translation: translation,
    items: items,
    isExpressionMode: isExpressionMode,
    openItem: openItem,
    isSaving: isSaving,
    problem: problem,
  );
}

final class FromTextSaved extends FromTextState {
  const FromTextSaved({required this.needsApiKey});

  final bool needsApiKey;

  @override
  bool operator ==(Object other) =>
      other is FromTextSaved && other.needsApiKey == needsApiKey;

  @override
  int get hashCode => needsApiKey.hashCode;
}

class FromTextBloc extends Bloc<FromTextEvent, FromTextState> {
  FromTextBloc({
    required this._language,
    required this._translator,
    required this._settings,
    required this._queue,
  }) : super(const FromTextEntering()) {
    on<FromTextConfirmed>(_onConfirmed);
    on<FromTextBackRequested>(_onBackRequested);
    on<FromTextTranslationRetried>(_onTranslationRetried);
    on<FromTextWordTapped>(_onWordTapped);
    on<FromTextExpressionModeToggled>(_onExpressionModeToggled);
    on<FromTextSelectionRemoved>(_onSelectionRemoved);
    on<FromTextSaveRequested>(_onSaveRequested);
  }

  static const maxTextLength = 2000;

  static bool canConfirm(String text) =>
      text.trim().isNotEmpty && text.trim().runes.length <= maxTextLength;

  final Language _language;
  final TextTranslator _translator;
  final SettingsRepository _settings;
  final WordQueue _queue;
  final _textsInTranslation = <String>{};
  FromTextSelecting? _leftSelection;

  Future<void> _onConfirmed(
    FromTextConfirmed event,
    Emitter<FromTextState> emit,
  ) async {
    if (state is! FromTextEntering || !canConfirm(event.text)) return;
    final text = event.text.trim();
    final left = _leftSelection;
    final selection = left != null && left.text == text
        ? left
        : FromTextSelecting(text: text, tokens: tokenize(text));
    emit(selection);
    if (selection.translation == null && !_textsInTranslation.contains(text)) {
      await _translate(text, emit);
    }
  }

  void _onBackRequested(
    FromTextBackRequested event,
    Emitter<FromTextState> emit,
  ) {
    final current = state;
    if (current is! FromTextSelecting || current.isSaving) return;
    _leftSelection = current.withSelection(
      items: current.items,
      isExpressionMode: false,
    );
    emit(const FromTextEntering());
  }

  Future<void> _onTranslationRetried(
    FromTextTranslationRetried event,
    Emitter<FromTextState> emit,
  ) async {
    final current = state;
    if (current is! FromTextSelecting ||
        current.translation is! TranslationFailed) {
      return;
    }
    emit(current.withTranslation(null));
    await _translate(current.text, emit);
  }

  Future<void> _translate(String text, Emitter<FromTextState> emit) async {
    TextTranslation translation;
    _textsInTranslation.add(text);
    try {
      translation = await _translator.translate(
        text,
        studied: _language,
        native: await _settings.nativeLanguage(),
      );
    } catch (error, stackTrace) {
      addError(error, stackTrace);
      translation = const TranslationFailed(StepError.unexpected);
    }
    _textsInTranslation.remove(text);
    if (state case final FromTextSelecting current when current.text == text) {
      emit(current.withTranslation(translation));
    } else if (_leftSelection case final left? when left.text == text) {
      _leftSelection = left.withTranslation(translation);
    }
  }

  void _onWordTapped(FromTextWordTapped event, Emitter<FromTextState> emit) {
    final current = state;
    if (current is! FromTextSelecting || current.isSaving) return;
    emit(
      current.isExpressionMode
          ? _collect(current, event.tokenIndex)
          : _toggle(current, event.tokenIndex),
    );
  }

  FromTextSelecting _toggle(FromTextSelecting current, int token) {
    final isSelected = current.selectedTokens.contains(token);
    if (!isSelected && _isTooLong(current, {token})) {
      return _reject(current);
    }
    return current.withSelection(
      items: [
        for (final item in current.items)
          if (!item.contains(token)) item,
        if (!isSelected) {token},
      ],
      isExpressionMode: false,
    );
  }

  FromTextSelecting _collect(FromTextSelecting current, int token) {
    final open = current.openItem == null
        ? const <int>{}
        : current.items[current.openItem!];
    final collected = open.contains(token)
        ? open.difference({token})
        : open.union({token});
    if (collected.length > open.length && _isTooLong(current, collected)) {
      return _reject(current);
    }
    final items = <Set<int>>[];
    int? openItem;
    for (final (index, item) in current.items.indexed) {
      final isOpen = index == current.openItem;
      final kept = isOpen ? collected : item.difference({token});
      if (kept.isEmpty) continue;
      if (isOpen) openItem = items.length;
      items.add(kept);
    }
    if (current.openItem == null) {
      openItem = items.length;
      items.add(collected);
    }
    return current.withSelection(
      items: items,
      isExpressionMode: true,
      openItem: openItem,
    );
  }

  bool _isTooLong(FromTextSelecting current, Set<int> item) =>
      current.expressionOf(item).text.runes.length > WordQueue.maxInputLength;

  FromTextSelecting _reject(FromTextSelecting current) => current.withSelection(
    items: current.items,
    isExpressionMode: current.isExpressionMode,
    openItem: current.openItem,
    problem: FromTextProblem.expressionTooLong,
  );

  void _onExpressionModeToggled(
    FromTextExpressionModeToggled event,
    Emitter<FromTextState> emit,
  ) {
    final current = state;
    if (current is! FromTextSelecting || current.isSaving) return;
    emit(
      current.withSelection(
        items: current.items,
        isExpressionMode: !current.isExpressionMode,
      ),
    );
  }

  void _onSelectionRemoved(
    FromTextSelectionRemoved event,
    Emitter<FromTextState> emit,
  ) {
    final current = state;
    if (current is! FromTextSelecting || current.isSaving) return;
    final open = current.openItem;
    emit(
      current.withSelection(
        items: [...current.items]..removeAt(event.itemIndex),
        isExpressionMode: current.isExpressionMode,
        openItem: switch (open) {
          null => null,
          _ when open == event.itemIndex => null,
          _ when open > event.itemIndex => open - 1,
          _ => open,
        },
      ),
    );
  }

  Future<void> _onSaveRequested(
    FromTextSaveRequested event,
    Emitter<FromTextState> emit,
  ) async {
    final current = state;
    if (current is! FromTextSelecting ||
        current.isSaving ||
        current.items.isEmpty) {
      return;
    }
    emit(
      current.withSelection(
        items: current.items,
        isExpressionMode: false,
        isSaving: true,
      ),
    );
    try {
      final needsApiKey = await _queue.addFromText(
        language: _language,
        text: current.text,
        expressions: current.expressions,
        translation: switch (current.translation) {
          Translated(:final translation) => translation,
          _ => null,
        },
      );
      emit(FromTextSaved(needsApiKey: needsApiKey));
    } catch (error, stackTrace) {
      addError(error, stackTrace);
      if (state case final FromTextSelecting latest) {
        emit(
          latest.withSelection(
            items: latest.items,
            isExpressionMode: false,
            problem: FromTextProblem.saveFailed,
          ),
        );
      }
    }
  }
}
