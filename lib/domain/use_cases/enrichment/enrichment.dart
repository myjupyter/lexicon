import 'dart:async';

import 'package:lexicon/data/repositories/context_repository.dart';
import 'package:lexicon/data/repositories/settings_repository.dart';
import 'package:lexicon/data/repositories/word_repository.dart';
import 'package:lexicon/domain/models/json_schema.dart';
import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/domain/models/language_profile.dart';
import 'package:lexicon/domain/models/language_model.dart';
import 'package:lexicon/domain/models/pipeline.dart';
import 'package:lexicon/domain/models/retry_policy.dart';
import 'package:lexicon/domain/models/source_context.dart';
import 'package:lexicon/domain/models/word.dart';
import 'package:lexicon/domain/models/word_group.dart';
import 'package:lexicon/domain/use_cases/context/match_handler.dart';
import 'package:lexicon/domain/use_cases/context/text_links.dart';
import 'package:lexicon/domain/use_cases/pipeline/pipeline_definition.dart';
import 'package:lexicon/domain/use_cases/enrichment/choose_handler.dart';
import 'package:lexicon/domain/use_cases/enrichment/classify_handler.dart';
import 'package:lexicon/domain/use_cases/enrichment/details_handler.dart';
import 'package:lexicon/domain/use_cases/enrichment/group_handler.dart';
import 'package:lexicon/domain/use_cases/enrichment/mark_handler.dart';
import 'package:lexicon/domain/use_cases/enrichment/refill_handler.dart';

const classifyStep = 'classify';
const chooseStep = 'choose';
const groupStep = 'group';
const detailsStep = 'details';
const matchStep = 'match';
const refillStep = 'refill';
const markStep = 'mark';

List<WordGroup> expectingDetails(Language language, List<WordGroup> groups) {
  final profile = profileFor(language);
  return [
    for (final group in withGroupIds(groups))
      profile.detailsFor(group.partOfSpeech) == null
          ? group
          : group.awaitingDetails(),
  ];
}

List<NewStep> groupSteps(List<WordGroup> groups) => [
  for (final group in groups) NewStep(groupStep, argument: group.id),
];

List<NewStep> matchSteps(List<ContextLink> links) => [
  for (final link in links) NewStep(matchStep, argument: link.id),
];

List<NewStep> detailsSteps(List<WordGroup> groups) => [
  for (final group in groups)
    if (group.expectsDetails) NewStep(detailsStep, argument: group.id),
];

PipelineDefinition enrichmentPipeline({
  required SettingsRepository settings,
  required WordRepository words,
  required ContextRepository contexts,
  required TextLinks links,
  required void Function(String lemma) onDuplicate,
}) {
  final requests = ModelRequests(settings: settings);
  return PipelineDefinition(
    type: enrichPipeline,
    subjectType: wordSubjectType,
    firstSteps: const [NewStep(classifyStep)],
    onDone: (run) async {
      await words.markFilled(run.subject.id);
      await words.markReady(run.subject.id);
    },
    handlers: {
      classifyStep: ClassifyHandler(
        requests: requests,
        words: words,
        contexts: contexts,
        links: links,
        onDuplicate: onDuplicate,
      ),
      chooseStep: const ChooseHandler(),
      refillStep: RefillHandler(
        requests: requests,
        words: words,
        contexts: contexts,
        links: links,
      ),
      groupStep: GroupHandler(requests: requests, words: words),
      detailsStep: DetailsHandler(requests: requests, words: words),
      matchStep: MatchHandler(
        requests: requests,
        words: words,
        contexts: contexts,
      ),
      markStep: MarkHandler(words: words, contexts: contexts),
    },
  );
}

class ModelRequests {
  const ModelRequests({required this._settings});

  final SettingsRepository _settings;

  Future<StepResult> send({
    required String systemInstruction,
    required String userMessage,
    required JsonSchema responseSchema,
    required FutureOr<StepResult> Function(String response, String modelId)
    onResponse,
  }) async {
    final session = await _settings.session();
    if (session == null) return const QueueFailure(StepError.missingKey);
    final ModelSession(:model, :modelId) = session;
    try {
      return await onResponse(
        await model.generateJson(
          modelId: modelId,
          systemInstruction: systemInstruction,
          userMessage: userMessage,
          responseSchema: responseSchema,
        ),
        modelId,
      );
    } on LanguageModelException catch (error) {
      return _failureFor(error);
    } on FormatException {
      return const WordFailure(StepError.invalidOutput);
    }
  }

  StepResult _failureFor(LanguageModelException error) => switch (error) {
    Truncated() ||
    EmptyResponse() => const WordFailure(StepError.invalidOutput),
    Blocked() => const WordFailure(StepError.blocked),
    Network() => const QueueFailure(StepError.network),
    RateLimited() => const QueueFailure(StepError.rateLimited),
    InvalidKey() => const QueueFailure(StepError.invalidKey),
    ModelUnavailable() => const QueueFailure(StepError.modelUnavailable),
    RegionUnsupported() => const QueueFailure(StepError.regionUnsupported),
    ServerError() => const QueueFailure(StepError.serverError),
  };
}

RetryPolicy enrichmentRetryPolicy(StepError error) => switch (error) {
  StepError.invalidOutput => const RetryPolicy(maxAttempts: 2),
  StepError.serverError => const RetryPolicy(
    maxAttempts: 4,
    backoff: Backoff.exponential,
    baseDelay: Duration(seconds: 5),
  ),
  StepError.rateLimited => const RetryPolicy(
    maxAttempts: 4,
    backoff: Backoff.linear,
    baseDelay: Duration(seconds: 60),
  ),
  _ => const RetryPolicy(),
};
