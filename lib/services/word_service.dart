import 'package:uuid/uuid.dart';

import '../data/word_repository.dart';
import '../domain/analysis_result.dart';
import '../domain/language.dart';
import '../domain/language_model.dart';
import '../domain/word_entry.dart';
import 'settings_service.dart';
import 'word_prompt.dart';
import 'word_response_parser.dart';

sealed class WordServiceException implements Exception {
  const WordServiceException();
}

final class EmptyInput extends WordServiceException {
  const EmptyInput();
}

final class InputTooLong extends WordServiceException {
  const InputTooLong();
}

final class MissingApiKey extends WordServiceException {
  const MissingApiKey();
}

final class InvalidModelOutput extends WordServiceException {
  const InvalidModelOutput();
}

class WordService {
  const WordService({
    required this._model,
    required this._modelId,
    required this._repository,
    required this._settings,
  });

  static const maxInputLength = 60;
  static const _maxAttempts = 2;

  final LanguageModel _model;
  final String _modelId;
  final WordRepository _repository;
  final SettingsService _settings;

  Future<List<WordEntry>> listWords() => _repository.listNewestFirst();

  Future<WordEntry?> findWord(String id) => _repository.findById(id);

  Future<void> deleteWord(String id) => _repository.delete(id);

  Future<AnalysisResult> analyze(String input) async {
    final word = input.trim();
    if (word.isEmpty) throw const EmptyInput();
    if (word.runes.length > maxInputLength) throw const InputTooLong();

    final savedWord = await _repository.findByLemmaOrEnteredWord(word);
    if (savedWord != null) return AlreadySaved(savedWord.id);
    if (!await _settings.hasApiKey()) throw const MissingApiKey();

    final result = await _requestAnalysis(
      word,
      await _settings.nativeLanguage(),
    );
    return result is Analyzed ? _saveUnlessDuplicate(result) : result;
  }

  Future<AnalysisResult> _requestAnalysis(String word, Language native) async {
    final prompt = WordPrompt(
      studied: SettingsService.studiedLanguage,
      native: native,
    );
    final parser = WordResponseParser(
      expectsTranslations: prompt.withTranslations,
      buildEntry: ({required lemma, required transcription, required senses}) =>
          WordEntry(
            id: const Uuid().v4(),
            enteredWord: word,
            lemma: lemma,
            transcription: transcription,
            studiedLanguage: prompt.studied,
            nativeLanguage: prompt.native,
            senses: senses,
            modelId: _modelId,
            createdAt: DateTime.now(),
          ),
    );
    for (var attempt = 0; attempt < _maxAttempts; attempt++) {
      final result = await _attemptAnalysis(word, prompt, parser);
      if (result != null) return result;
    }
    throw const InvalidModelOutput();
  }

  Future<AnalysisResult?> _attemptAnalysis(
    String word,
    WordPrompt prompt,
    WordResponseParser parser,
  ) async {
    try {
      return parser.parse(
        await _model.generateJson(
          systemInstruction: prompt.systemInstruction,
          userMessage: word,
          responseSchema: prompt.responseSchema,
        ),
      );
    } on Truncated {
      return null;
    } on EmptyResponse {
      return null;
    } on FormatException {
      return null;
    }
  }

  Future<AnalysisResult> _saveUnlessDuplicate(Analyzed result) async {
    final savedWord = await _repository.findByLemmaOrEnteredWord(
      result.entry.lemma,
    );
    if (savedWord != null) return AlreadySaved(savedWord.id);
    await _repository.insert(result.entry);
    return result;
  }
}
