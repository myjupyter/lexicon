import 'dart:async';

import 'package:uuid/uuid.dart';

import 'package:lexicon/data/repositories/context_repository.dart';
import 'package:lexicon/data/repositories/language_repository.dart';
import 'package:lexicon/data/repositories/settings_repository.dart';
import 'package:lexicon/data/repositories/word_repository.dart';
import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/domain/models/language_profile.dart';
import 'package:lexicon/domain/models/pipeline.dart';
import 'package:lexicon/domain/models/pipeline_store.dart';
import 'package:lexicon/domain/models/source_context.dart';
import 'package:lexicon/domain/models/text_tokens.dart';
import 'package:lexicon/domain/models/word.dart';
import 'package:lexicon/domain/models/word_group.dart';
import 'package:lexicon/domain/models/word_variant.dart';
import 'package:lexicon/utils/lookup_key.dart';
import 'package:lexicon/domain/use_cases/conjugation/conjugation_pipeline.dart';
import 'package:lexicon/domain/use_cases/context/text_links.dart';
import 'package:lexicon/domain/use_cases/context/translation_pipeline.dart';
import 'package:lexicon/domain/use_cases/enrichment/enrichment.dart';
import 'package:lexicon/domain/use_cases/pipeline/pipeline_definition.dart';
import 'package:lexicon/domain/use_cases/pipeline/pipeline_worker.dart';
import 'package:lexicon/domain/use_cases/pipeline/run_edits.dart';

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
    this.needsAiSetup = false,
  });

  final String wordId;
  final bool wasAlreadySaved;
  final bool needsAiSetup;
}

class SeparateVariant {
  const SeparateVariant(this.lemma, {this.wasAlreadySaved = false});

  final String lemma;
  final bool wasAlreadySaved;
}

class ChoiceOutcome {
  const ChoiceOutcome(this.shownId, {this.alreadySaved = const []});

  final String shownId;
  final List<String> alreadySaved;
}

class WordQueue {
  WordQueue({
    required this._words,
    required this._contexts,
    required this._links,
    required this._pipeline,
    required this._settings,
    required this._languages,
    required this._worker,
    required this._enrichment,
    required this.duplicates,
    this._now = DateTime.now,
  });

  static const maxInputLength = 60;
  static const _requestedByUser = 1;

  final WordRepository _words;
  final ContextRepository _contexts;
  final TextLinks _links;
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

    final language = (await _languages.selection()).active!;
    final savedId = await _words.findIdByInput(entered, language: language);
    if (savedId != null) return AddedWord(savedId, wasAlreadySaved: true);

    final word = _newWord(
      entered,
      language: language,
      nativeLanguage: await _settings.nativeLanguage(),
      modelId: await _settings.modelId() ?? '',
      createdAt: _now(),
    );
    await _pipeline.transaction(() => _insert(word, _enrichment.firstSteps));
    unawaited(wake());
    return AddedWord(word.id, needsAiSetup: !await _settings.isAiSetUp());
  }

  Future<bool> addFromText({
    required Language language,
    required String text,
    required List<SelectedExpression> expressions,
    String? translation,
  }) async {
    if (expressions.isEmpty) throw const EmptyInput();
    if (expressions.any((each) => each.text.runes.length > maxInputLength)) {
      throw const InputTooLong();
    }

    final nativeLanguage = await _settings.nativeLanguage();
    final modelId = await _settings.modelId() ?? '';
    final context = SourceContext(
      id: const Uuid().v4(),
      studiedLanguage: language,
      nativeLanguage: nativeLanguage,
      text: text,
      translation: translation,
      createdAt: _now(),
    );
    await _pipeline.transaction(() async {
      await _contexts.save(context);
      if (context.awaitsTranslation) await _queueTranslation(context);
      for (final expression in expressions) {
        var wordId = await _words.findIdByInput(
          expression.text,
          language: language,
        );
        if (wordId == null) {
          final word = _newWord(
            expression.text,
            language: language,
            nativeLanguage: nativeLanguage,
            modelId: modelId,
            createdAt: context.createdAt,
          );
          await _insert(word, _enrichment.firstSteps);
          wordId = word.id;
        }
        await _links.attach(wordId, context.id, expression.spans);
      }
    });
    unawaited(wake());
    return !await _settings.isAiSetUp();
  }

  Future<void> retry(String wordId) async {
    await _pipeline.transaction(() async {
      final run = await _enrichmentRunOf(wordId);
      if (run?.status == PipelineStatus.failed) {
        await requeueRun(_pipeline, run!);
      }
    });
    unawaited(resume());
  }

  Future<void> refill(String wordId) async {
    await _pipeline.transaction(() => _queueRefill(wordId));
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
      await _pipeline.transaction(() async {
        await _links.move(from: wordId, to: savedId);
        await _words.delete(wordId);
      });
      unawaited(wake());
      return savedId;
    }
    await _pipeline.transaction(() async {
      await _words.updateWord(word.copyWith(enteredWord: suggestion));
      await requeueRun(_pipeline, run!);
    });
    unawaited(wake());
    return wordId;
  }

  Future<ChoiceOutcome> choose(
    String wordId,
    List<WordVariant> selected,
  ) async {
    final outcome = await _pipeline.transaction(
      () => _confirm(wordId, selected),
    );
    unawaited(wake());
    return outcome;
  }

  Future<SeparateVariant?> addVariant(
    String wordId,
    WordVariant variant,
  ) async {
    final separate = await _pipeline.transaction(
      () => _append(wordId, variant),
    );
    unawaited(wake());
    return separate;
  }

  Future<void> requestConjugation(String wordId, int groupIndex) async {
    await _pipeline.transaction(() => _queueConjugation(wordId, groupIndex));
    unawaited(wake());
  }

  Future<void> retryConjugation(String wordId) async {
    await _pipeline.transaction(() async {
      final run = await _pipeline.findRunForSubject(
        Subject(wordSubjectType, wordId),
        conjugatePipeline,
      );
      if (run?.status == PipelineStatus.failed) {
        await requeueRun(_pipeline, run!);
      }
    });
    unawaited(resume());
  }

  Future<void> delete(String wordId) async {
    await _words.delete(wordId);
    unawaited(wake());
  }

  Word _newWord(
    String entered, {
    required Language language,
    required Language nativeLanguage,
    required String modelId,
    required DateTime createdAt,
  }) => Word(
    id: const Uuid().v4(),
    enteredWord: entered,
    studiedLanguage: language,
    nativeLanguage: nativeLanguage,
    modelId: modelId,
    createdAt: createdAt,
  );

  Future<void> _queueTranslation(SourceContext context) => _pipeline.insertRun(
    PipelineRun(
      id: const Uuid().v4(),
      subject: Subject(contextSubjectType, context.id),
      type: translatePipeline,
      createdAt: context.createdAt,
      lane: context.studiedLanguage.code,
    ),
    const [NewStep(translateStep)],
  );

  Future<void> _queueRefill(String wordId) async {
    final word = await _words.findWord(wordId);
    final run = await _enrichmentRunOf(wordId);
    if (word == null || !SavedWord(word: word, run: run).canBeRefilled) return;
    final conjugation = await _pipeline.findRunForSubject(
      _subjectOf(wordId),
      conjugatePipeline,
    );
    if (conjugation != null) await _pipeline.deleteRun(conjugation.id);
    await _pipeline.insertRun(
      PipelineRun(
        id: const Uuid().v4(),
        subject: _subjectOf(wordId),
        type: _enrichment.type,
        createdAt: _now(),
        lane: word.studiedLanguage.code,
        priority: _requestedByUser,
      ),
      const [NewStep(refillStep)],
    );
  }

  Future<void> _queueConjugation(String wordId, int groupIndex) async {
    final word = await _words.findWord(wordId);
    if (word == null) return;
    final group = word.groups[groupIndex];
    final builder = conjugationFor(word.studiedLanguage, group);
    if (builder == null ||
        builder.requestedTables.isEmpty ||
        group.conjugation != null) {
      return;
    }
    final step = NewStep(conjugateStep, argument: group.id);
    final subject = Subject(wordSubjectType, wordId);
    final run = await _pipeline.findRunForSubject(subject, conjugatePipeline);
    final isUnderWay =
        run?.status == PipelineStatus.pending ||
        run?.status == PipelineStatus.running;
    final isQueued =
        run != null &&
        (await _pipeline.stepsOf(run.id)).any(
          (saved) =>
              saved.argument == step.argument &&
              saved.status != PipelineStatus.done,
        );
    if (isQueued) return;
    if (isUnderWay) return _pipeline.appendSteps(run!.id, [step]);
    await _pipeline.insertRun(
      PipelineRun(
        id: const Uuid().v4(),
        subject: subject,
        type: conjugatePipeline,
        createdAt: _now(),
        lane: word.studiedLanguage.code,
        priority: _requestedByUser,
      ),
      [step],
    );
  }

  Future<ChoiceOutcome> _confirm(
    String wordId,
    List<WordVariant> selected,
  ) async {
    final word = await _words.findWord(wordId);
    final run = await _enrichmentRunOf(wordId);
    if (word == null || run?.error != StepError.ambiguous || selected.isEmpty) {
      return ChoiceOutcome(wordId);
    }

    final chosenByLemma = <String, List<WordVariant>>{};
    for (final variant in word.variants.where(selected.contains)) {
      (chosenByLemma[lookupKey(variant.lemma)] ??= []).add(variant);
    }
    final alreadySaved = <String>[];
    final savedIds = <String>[];
    final remaining = <List<WordVariant>>[];
    String? savedInTextId;
    for (final chosen in _usedInTextFirst(chosenByLemma.values)) {
      final savedId = await _words.findIdByLemma(
        chosen.first.lemma,
        language: word.studiedLanguage,
        excludingId: wordId,
      );
      if (savedId == null) {
        remaining.add(chosen);
      } else {
        savedIds.add(savedId);
        alreadySaved.add(chosen.first.lemma);
        if (_isUsedInText(chosen)) savedInTextId ??= savedId;
      }
    }
    if (remaining.isEmpty && savedIds.isEmpty) return ChoiceOutcome(wordId);
    final textOwnerId =
        savedInTextId ?? (remaining.isEmpty ? savedIds.first : null);
    if (textOwnerId != null) {
      await _links.move(from: wordId, to: textOwnerId);
    }
    if (remaining.isEmpty) {
      await _words.delete(wordId);
      return ChoiceOutcome(savedIds.first, alreadySaved: alreadySaved);
    }

    final first = _cardFor(word, remaining.first);
    await _words.updateWord(first);
    await _appendGroups(run!, first.groups);
    for (final chosen in remaining.skip(1)) {
      final other = _cardFor(word, chosen, id: const Uuid().v4());
      await _insert(other, _fillSteps(other.groups));
    }
    return ChoiceOutcome(wordId, alreadySaved: alreadySaved);
  }

  bool _isUsedInText(List<WordVariant> variants) =>
      variants.any((variant) => variant.usedInText);

  List<List<WordVariant>> _usedInTextFirst(Iterable<List<WordVariant>> all) => [
    ...all.where(_isUsedInText),
    ...all.where((variants) => !_isUsedInText(variants)),
  ];

  Future<SeparateVariant?> _append(String wordId, WordVariant variant) async {
    final word = await _words.findWord(wordId);
    final run = await _enrichmentRunOf(wordId);
    if (word == null || run == null || !word.variants.contains(variant)) {
      return null;
    }
    if (run.error == StepError.ambiguous) return null;
    if (lookupKey(variant.lemma) != lookupKey(word.headword)) {
      return _addAsOwnWord(word, variant);
    }

    final added = expectingDetails(word.studiedLanguage, variant.hintedGroups);
    await _words.updateWord(
      word.copyWith(
        groups: [...word.groups, ...added],
        variants: [...word.variants]..remove(variant),
      ),
    );
    final postponed = await postponeSteps(_pipeline, run, kind: detailsStep);
    await postponeSteps(_pipeline, run, kind: markStep);
    await _pipeline.appendSteps(run.id, [
      ...groupSteps(added),
      ...await _links.matchStepsFor(wordId),
      ...postponed,
      ...detailsSteps(added),
      const NewStep(markStep),
    ]);
    if (run.status == PipelineStatus.done ||
        run.status == PipelineStatus.failed) {
      await requeueRun(_pipeline, run);
    }
    return null;
  }

  Future<SeparateVariant> _addAsOwnWord(Word word, WordVariant variant) async {
    final savedId = await _words.findIdByLemma(
      variant.lemma,
      language: word.studiedLanguage,
      excludingId: word.id,
    );
    await _words.updateWord(
      word.copyWith(
        variants: [
          for (final other in word.variants)
            if (lookupKey(other.lemma) != lookupKey(variant.lemma)) other,
        ],
      ),
    );
    if (savedId != null) {
      return SeparateVariant(variant.lemma, wasAlreadySaved: true);
    }
    final card = _cardFor(
      word,
      [variant],
      id: const Uuid().v4(),
      createdAt: _now(),
    );
    await _insert(card, _fillSteps(card.groups));
    return SeparateVariant(variant.lemma);
  }

  List<NewStep> _fillSteps(List<WordGroup> groups) => [
    ...groupSteps(groups),
    ...detailsSteps(groups),
    const NewStep(markStep),
  ];

  Word _cardFor(
    Word word,
    List<WordVariant> chosen, {
    String? id,
    DateTime? createdAt,
  }) {
    final lemma = chosen.first.lemma;
    return Word(
      id: id ?? word.id,
      enteredWord: word.enteredWord,
      lemma: lemma,
      studiedLanguage: word.studiedLanguage,
      nativeLanguage: word.nativeLanguage,
      groups: expectingDetails(word.studiedLanguage, [
        for (final variant in chosen) ...variant.hintedGroups,
      ]),
      variants: [
        for (final variant in word.variants)
          if (lookupKey(variant.lemma) == lookupKey(lemma) &&
              !chosen.contains(variant))
            variant,
      ],
      modelId: word.modelId,
      createdAt: createdAt ?? word.createdAt,
    );
  }

  Future<void> _appendGroups(PipelineRun run, List<WordGroup> groups) async {
    for (final step in await _pipeline.stepsOf(run.id)) {
      if (step.kind == chooseStep) {
        await _pipeline.updateStep(step.withOutcome(PipelineStatus.done));
      }
    }
    await _pipeline.appendSteps(run.id, [
      ...groupSteps(groups),
      ...await _links.matchStepsFor(run.subject.id),
      ...detailsSteps(groups),
      const NewStep(markStep),
    ]);
    await _pipeline.updateRun(run.withStatus(PipelineStatus.pending));
  }

  Future<void> _insert(Word word, List<NewStep> steps) async {
    await _words.insertWord(word);
    await _pipeline.insertRun(
      PipelineRun(
        id: const Uuid().v4(),
        subject: _subjectOf(word.id),
        type: _enrichment.type,
        createdAt: word.createdAt,
        lane: word.studiedLanguage.code,
      ),
      steps,
    );
  }

  Future<PipelineRun?> _enrichmentRunOf(String wordId) =>
      _pipeline.findRunForSubject(_subjectOf(wordId), _enrichment.type);

  Subject _subjectOf(String wordId) => Subject(_enrichment.subjectType, wordId);
}
