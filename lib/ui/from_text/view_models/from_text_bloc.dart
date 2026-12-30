import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lexicon/data/repositories/draft_repository.dart';
import 'package:lexicon/data/repositories/settings_repository.dart';
import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/domain/models/pipeline.dart';
import 'package:lexicon/domain/models/text_draft.dart';
import 'package:lexicon/domain/models/text_tokens.dart';
import 'package:lexicon/domain/use_cases/context/text_translator.dart';
import 'package:lexicon/domain/use_cases/word_queue.dart';

sealed class FromTextEvent {
  const FromTextEvent();
}

final class FromTextOpened extends FromTextEvent {
  const FromTextOpened();
}

final class FromTextEdited extends FromTextEvent {
  const FromTextEdited(this.text);

  final String text;
}

final class FromTextCleared extends FromTextEvent {
  const FromTextCleared();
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

final class FromTextExpressionCompleted extends FromTextEvent {
  const FromTextExpressionCompleted();
}

final class FromTextExpressionCleared extends FromTextEvent {
  const FromTextExpressionCleared();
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
  const FromTextEntering({this.restored = ''});

  /// The content the text field had the last time.
  final String restored;

  @override
  bool operator ==(Object other) =>
      other is FromTextEntering && other.restored == restored;

  @override
  int get hashCode => restored.hashCode;
}

final class FromTextSelecting extends FromTextState {
  const FromTextSelecting({
    required this.text,
    required this.tokens,
    this.translation,
    this.items = const [],
    this.open = const {},
    this.isSaving = false,
    this.problem,
  });

  final String text;
  final List<TextToken> tokens;
  final TextTranslation? translation;
  final List<Set<int>> items;

  /// The words of the expression still being collected.
  final Set<int> open;
  final bool isSaving;
  final FromTextProblem? problem;

  Set<int> get itemTokens => {for (final item in items) ...item};

  List<SelectedExpression> get expressions => [
    for (final item in items) expressionOf(item),
  ];

  SelectedExpression expressionOf(Set<int> tokenIndexes) =>
      SelectedExpression.of([for (final index in tokenIndexes) tokens[index]]);

  FromTextSelecting withTranslation(TextTranslation? translation) =>
      FromTextSelecting(
        text: text,
        tokens: tokens,
        translation: translation,
        items: items,
        open: open,
        isSaving: isSaving,
        problem: problem,
      );

  FromTextSelecting withSelection({
    List<Set<int>>? items,
    Set<int>? open,
    bool isSaving = false,
    FromTextProblem? problem,
  }) => FromTextSelecting(
    text: text,
    tokens: tokens,
    translation: translation,
    items: items ?? this.items,
    open: open ?? this.open,
    isSaving: isSaving,
    problem: problem,
  );
}

final class FromTextSaved extends FromTextState {
  const FromTextSaved({required this.needsAiSetup});

  final bool needsAiSetup;

  @override
  bool operator ==(Object other) =>
      other is FromTextSaved && other.needsAiSetup == needsAiSetup;

  @override
  int get hashCode => needsAiSetup.hashCode;
}

class FromTextBloc extends Bloc<FromTextEvent, FromTextState> {
  FromTextBloc({
    required this._language,
    required this._translator,
    required this._settings,
    required this._queue,
    required this._drafts,
  }) : super(const FromTextEntering()) {
    on<FromTextOpened>(_onOpened);
    on<FromTextEdited>(_onEdited);
    on<FromTextCleared>(_onCleared);
    on<FromTextConfirmed>(_onConfirmed);
    on<FromTextBackRequested>(_onBackRequested);
    on<FromTextTranslationRetried>(_onTranslationRetried);
    on<FromTextWordTapped>(_onWordTapped);
    on<FromTextExpressionCompleted>(_onExpressionCompleted);
    on<FromTextExpressionCleared>(_onExpressionCleared);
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
  final DraftRepository _drafts;
  final _textsInTranslation = <String>{};
  FromTextSelecting? _leftSelection;
  String _fieldText = '';
  Language? _native;
  bool _hasInput = false;

  @override
  void onChange(Change<FromTextState> change) {
    super.onChange(change);
    _keepDraft(change.nextState);
  }

  void _keepDraft(FromTextState state) {
    if (state is FromTextSaved) return;
    final selection = state is FromTextSelecting ? state : _leftSelection;
    final native = _native;
    _drafts
        .saveTextDraft(
          _language,
          TextDraft(
            text: _fieldText,
            confirmedText: selection?.text,
            items: selection?.items ?? const [],
            open: selection?.open ?? const {},
            translation: switch (selection?.translation) {
              Translated(:final translation) when native != null => (
                text: translation,
                native: native,
              ),
              _ => null,
            },
            isSelecting: state is FromTextSelecting,
          ),
        )
        .then((_) {}, onError: addError);
  }

  Future<void> _onOpened(
    FromTextOpened event,
    Emitter<FromTextState> emit,
  ) async {
    final draft = await _drafts.textDraft(_language);
    final native = await _settings.nativeLanguage();
    if (_hasInput || draft.isEmpty) return;
    _native = native;
    _fieldText = draft.text;
    final selection = _selectionFrom(draft, native);
    _leftSelection = selection;
    emit(FromTextEntering(restored: draft.text));
    if (selection == null || !draft.isSelecting) return;
    emit(selection);
    if (selection.translation == null) await _translate(selection.text, emit);
  }

  FromTextSelecting? _selectionFrom(TextDraft draft, Language native) {
    final text = draft.confirmedText;
    if (text == null) return null;
    final tokens = tokenize(text);
    Set<int> existing(Set<int> indexes) => {
      for (final index in indexes)
        if (index >= 0 && index < tokens.length) index,
    };
    return FromTextSelecting(
      text: text,
      tokens: tokens,
      translation: switch (draft.translation) {
        (:final text, native: final language) when language == native =>
          Translated(text),
        _ => null,
      },
      items: [
        for (final item in draft.items)
          if (existing(item) case final kept when kept.isNotEmpty) kept,
      ],
      open: existing(draft.open),
    );
  }

  void _onEdited(FromTextEdited event, Emitter<FromTextState> emit) {
    if (state is! FromTextEntering) return;
    _hasInput = true;
    _fieldText = event.text;
    _keepDraft(state);
  }

  void _onCleared(FromTextCleared event, Emitter<FromTextState> emit) {
    if (state is! FromTextEntering) return;
    _hasInput = true;
    _fieldText = '';
    _leftSelection = null;
    _keepDraft(state);
  }

  Future<void> _onConfirmed(
    FromTextConfirmed event,
    Emitter<FromTextState> emit,
  ) async {
    if (state is! FromTextEntering || !canConfirm(event.text)) return;
    final text = event.text.trim();
    _hasInput = true;
    _fieldText = event.text;
    final left = _leftSelection;
    final selection = left != null && left.text == text
        ? left
        : FromTextSelecting(text: text, tokens: tokenize(text));
    _leftSelection = selection;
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
    _leftSelection = current.withSelection();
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
      final native = await _settings.nativeLanguage();
      _native = native;
      translation = await _translator.translate(
        text,
        studied: _language,
        native: native,
      );
    } catch (error, stackTrace) {
      addError(error, stackTrace);
      translation = const TranslationFailed(StepError.unexpected);
    }
    _textsInTranslation.remove(text);
    if (isClosed) return;
    if (state case final FromTextSelecting current when current.text == text) {
      emit(current.withTranslation(translation));
    } else if (_leftSelection case final left? when left.text == text) {
      _leftSelection = left.withTranslation(translation);
      _keepDraft(state);
    }
  }

  void _onWordTapped(FromTextWordTapped event, Emitter<FromTextState> emit) {
    final current = state;
    if (current is! FromTextSelecting || current.isSaving) return;
    emit(_tap(current, event.tokenIndex));
  }

  FromTextSelecting _tap(FromTextSelecting current, int token) {
    if (current.open.contains(token)) {
      return current.withSelection(open: current.open.difference({token}));
    }
    final open = current.open.union({token});
    if (current.expressionOf(open).text.runes.length >
        WordQueue.maxInputLength) {
      return current.withSelection(problem: FromTextProblem.expressionTooLong);
    }
    return current.withSelection(
      items: [
        for (final item in current.items)
          if (item.difference({token}) case final kept when kept.isNotEmpty)
            kept,
      ],
      open: open,
    );
  }

  void _onExpressionCompleted(
    FromTextExpressionCompleted event,
    Emitter<FromTextState> emit,
  ) {
    final current = state;
    if (current is! FromTextSelecting ||
        current.isSaving ||
        current.open.isEmpty) {
      return;
    }
    emit(
      current.withSelection(
        items: [...current.items, current.open],
        open: const {},
      ),
    );
  }

  void _onExpressionCleared(
    FromTextExpressionCleared event,
    Emitter<FromTextState> emit,
  ) {
    final current = state;
    if (current is! FromTextSelecting || current.isSaving) return;
    emit(current.withSelection(open: const {}));
  }

  void _onSelectionRemoved(
    FromTextSelectionRemoved event,
    Emitter<FromTextState> emit,
  ) {
    final current = state;
    if (current is! FromTextSelecting || current.isSaving) return;
    emit(
      current.withSelection(
        items: [...current.items]..removeAt(event.itemIndex),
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
    emit(current.withSelection(isSaving: true));
    try {
      final needsAiSetup = await _queue.addFromText(
        language: _language,
        text: current.text,
        expressions: current.expressions,
        translation: switch (current.translation) {
          Translated(:final translation) => translation,
          _ => null,
        },
      );
      await _discardDraftOf(current);
      emit(FromTextSaved(needsAiSetup: needsAiSetup));
    } catch (error, stackTrace) {
      addError(error, stackTrace);
      if (state case final FromTextSelecting latest) {
        emit(latest.withSelection(problem: FromTextProblem.saveFailed));
      }
    }
  }

  /// A draft changed since the save began must survive it.
  Future<void> _discardDraftOf(FromTextSelecting saved) async {
    try {
      final draft = await _drafts.textDraft(_language);
      final isUnchanged =
          draft ==
          TextDraft(
            text: draft.text,
            confirmedText: saved.text,
            items: saved.items,
            open: saved.open,
            translation: draft.translation,
            isSelecting: draft.isSelecting,
          );
      if (isUnchanged) {
        await _drafts.saveTextDraft(_language, const TextDraft());
      }
    } catch (error, stackTrace) {
      addError(error, stackTrace);
    }
  }
}
