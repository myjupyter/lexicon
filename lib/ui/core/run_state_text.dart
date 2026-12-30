import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/domain/models/language_profile.dart';
import 'package:lexicon/domain/models/pipeline.dart';

String runStateText(PipelineRun run, Language language) => switch (run.status) {
  PipelineStatus.pending => switch (run.error) {
    final error? => 'Waiting · ${stepErrorText(error, language: language)}',
    null => 'Waiting',
  },
  PipelineStatus.running => 'In progress',
  PipelineStatus.failed =>
    'Failed · ${stepErrorText(run.error!, language: language)}',
  PipelineStatus.needsInput => switch (run.suggestion) {
    final suggestion? => 'Did you mean “$suggestion”?',
    null => stepErrorText(run.error!, language: language),
  },
  PipelineStatus.done => '',
};

String stepErrorText(StepError error, {Language? language}) => switch (error) {
  StepError.invalidOutput => 'The model returned an invalid response',
  StepError.serverError => 'The AI provider is having problems',
  StepError.rateLimited => 'The request limit is reached',
  StepError.network => 'Needs an internet connection',
  StepError.invalidKey =>
    'Your AI provider key is invalid or the balance has no money',
  StepError.modelUnavailable => 'The chosen model is unavailable',
  StepError.missingKey => 'AI is not set up',
  StepError.regionUnsupported =>
    'The AI provider is unavailable in your region',
  StepError.blocked => 'Blocked by safety filters',
  StepError.misspelled => 'This looks misspelled',
  StepError.wrongLanguage => switch (language) {
    final language? => profileFor(language).wrongLanguageMessage,
    null => 'This word is in another language',
  },
  StepError.notAWord => 'This does not look like a word',
  StepError.ambiguous => 'Choose which word you meant',
  StepError.awaitingAnswer => 'Waiting for your answer',
  StepError.unexpected => 'Something went wrong',
};

bool isFixedInSettings(StepError? error) => switch (error) {
  StepError.invalidKey ||
  StepError.missingKey ||
  StepError.modelUnavailable => true,
  _ => false,
};
