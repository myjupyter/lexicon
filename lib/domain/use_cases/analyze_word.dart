import 'package:uuid/uuid.dart';

import '../../data/repositories/settings_repository.dart';
import '../../data/repositories/word_repository.dart';
import '../models/analysis_result.dart';
import '../models/language.dart';
import '../models/language_model.dart';
import '../models/word_entry.dart';
import 'word_prompt.dart';
import 'word_response_parser.dart';

sealed class AnalyzeWordException implements Exception {
  const AnalyzeWordException();
}

final class EmptyInput extends AnalyzeWordException {
  const EmptyInput();
}

final class InputTooLong extends AnalyzeWordException {
  const InputTooLong();
}

final class MissingApiKey extends AnalyzeWordException {
  const MissingApiKey();
}

final class InvalidModelOutput extends AnalyzeWordException {
  const InvalidModelOutput();
}

class AnalyzeWord {
  const AnalyzeWord({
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
  final SettingsRepository _settings;

  Future<AnalysisResult> call(String input) async {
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
      studied: SettingsRepository.studiedLanguage,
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
