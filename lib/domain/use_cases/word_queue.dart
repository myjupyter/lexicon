import 'dart:async';

import 'package:uuid/uuid.dart';

import '../../data/repositories/language_repository.dart';
import '../../data/repositories/settings_repository.dart';
import '../../data/repositories/word_repository.dart';
import '../models/language.dart';
import '../models/pipeline.dart';
import '../models/pipeline_store.dart';
import '../models/word.dart';
import 'pipeline/pipeline_definition.dart';
import 'pipeline/pipeline_worker.dart';

sealed class AddWordException implements Exception {
  const AddWordException();
}

final class EmptyInput extends AddWordException {
  const EmptyInput();
}

final class InputTooLong extends AddWordException {
  const InputTooLong();
}

class AddedWord {
  const AddedWord(
    this.wordId, {
    this.wasAlreadySaved = false,
    this.needsApiKey = false,
  });

  final String wordId;
  final bool wasAlreadySaved;
  final bool needsApiKey;
}

class WordQueue {
  WordQueue({
    required this._words,
    required this._pipeline,
    required this._settings,
    required this._languages,
    required this._worker,
    required this._enrichment,
    required this.duplicates,
    this._now = DateTime.now,
  });

  static const maxInputLength = 60;

  final WordRepository _words;
  final PipelineStore _pipeline;
  final SettingsRepository _settings;
  final LanguageRepository _languages;
  final PipelineWorker _worker;
  final PipelineDefinition _enrichment;
  final DateTime Function() _now;
  final Stream<String> duplicates;

  StepError? get pause => _worker.pause;

  Stream<StepError?> get pauseChanges => _worker.pauseChanges;

  Future<void> wake() => _worker.wake();

  Future<void> resume() => _worker.resume();

  Future<AddedWord> add(String input) async {
    final entered = input.trim();
    if (entered.isEmpty) throw const EmptyInput();
    if (entered.runes.length > maxInputLength) throw const InputTooLong();

    final language = (await _languages.selection()).active ?? Language.en;
    final savedId = await _words.findIdByInput(entered, language: language);
    if (savedId != null) return AddedWord(savedId, wasAlreadySaved: true);

    final word = Word(
      id: const Uuid().v4(),
      enteredWord: entered,
      studiedLanguage: language,
      nativeLanguage: await _settings.nativeLanguage(),
      modelId: await _settings.modelId(),
      createdAt: _now(),
    );
    await _pipeline.transaction(() async {
      await _words.insertWord(word);
      await _pipeline.insertRun(
        PipelineRun(
          id: const Uuid().v4(),
          subject: _subjectOf(word.id),
          type: _enrichment.type,
          createdAt: word.createdAt,
          lane: language.code,
        ),
        _enrichment.firstSteps,
      );
    });
    unawaited(wake());
    return AddedWord(word.id, needsApiKey: !await _settings.hasApiKey());
  }

  Future<void> retry(String wordId) async {
    await _pipeline.transaction(() async {
      final run = await _enrichmentRunOf(wordId);
      if (run?.status == PipelineStatus.failed) await _requeue(run!);
    });
    unawaited(resume());
  }

  Future<String> acceptSuggestion(String wordId) async {
    final run = await _enrichmentRunOf(wordId);
    final suggestion = run?.suggestion;
    final word = await _words.findWord(wordId);
    if (suggestion == null || word == null) return wordId;

    final savedId = await _words.findIdByInput(
      suggestion,
      language: word.studiedLanguage,
      excludingId: wordId,
    );
    if (savedId != null) {
      await delete(wordId);
      return savedId;
    }
    await _pipeline.transaction(() async {
      await _words.updateWord(word.copyWith(enteredWord: suggestion));
      await _requeue(run!);
    });
    unawaited(wake());
    return wordId;
  }

  Future<void> delete(String wordId) async {
    await _words.delete(wordId);
    unawaited(wake());
  }

  Future<PipelineRun?> _enrichmentRunOf(String wordId) =>
      _pipeline.findRunForSubject(_subjectOf(wordId), _enrichment.type);

  Subject _subjectOf(String wordId) => Subject(_enrichment.subjectType, wordId);

  Future<void> _requeue(PipelineRun run) async {
    for (final step in await _pipeline.stepsOf(run.id)) {
      if (step.status != PipelineStatus.done) {
        await _pipeline.updateStep(
          step.withOutcome(PipelineStatus.pending, attempts: 0),
        );
      }
    }
    await _pipeline.updateRun(run.withStatus(PipelineStatus.pending));
  }
}
