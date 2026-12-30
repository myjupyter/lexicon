import 'package:lexicon/data/repositories/context_repository.dart';
import 'package:lexicon/data/repositories/word_repository.dart';
import 'package:lexicon/domain/models/pipeline.dart';
import 'package:lexicon/domain/models/retry_policy.dart';
import 'package:lexicon/domain/models/source_context.dart';
import 'package:lexicon/domain/models/word.dart';
import 'package:lexicon/domain/models/word_group.dart';
import 'package:lexicon/domain/use_cases/enrichment/enrichment.dart';
import 'package:lexicon/domain/use_cases/enrichment/response_json.dart';
import 'package:lexicon/domain/use_cases/pipeline/step_handler.dart';
import 'package:lexicon/domain/use_cases/context/match_prompt.dart';

typedef _Choice = ({int groupIndex, int senseIndex, String line});

class MatchHandler implements StepHandler {
  const MatchHandler({
    required this._requests,
    required this._words,
    required this._contexts,
  });

  final ModelRequests _requests;
  final WordRepository _words;
  final ContextRepository _contexts;

  @override
  RetryPolicy retryPolicyFor(StepError error) => enrichmentRetryPolicy(error);

  @override
  Future<StepResult> execute(PipelineRun run, PipelineStep step) async {
    final word = await _words.findWord(run.subject.id);
    if (word == null) return const StepDiscarded();
    final saved = await _contexts.findByLink(step.argument!);
    if (saved == null || saved.link.wordId != word.id) {
      return const StepSucceeded();
    }
    final choices = _choicesOf(word);
    if (choices.isEmpty) return const StepSucceeded();
    final prompt = MatchPrompt(
      studied: word.studiedLanguage,
      labels: choices.keys.toList(),
    );
    return _requests.send(
      systemInstruction: prompt.systemInstruction,
      userMessage: _message(word, saved, choices),
      responseSchema: prompt.responseSchema,
      onResponse: (response, _) {
        final label = asText(decodeResponse(response)['sense'], 'sense');
        final choice = choices[label];
        if (choice == null && label != MatchPrompt.noSense) {
          throw FormatException('Unknown sense', label);
        }
        return StepSucceeded(
          write: () => _contexts.saveMatch(
            saved.link.id,
            groupIndex: choice?.groupIndex,
            senseIndex: choice?.senseIndex,
          ),
        );
      },
    );
  }

  Map<String, _Choice> _choicesOf(Word word) => {
    for (final (groupIndex, group) in word.groups.indexed)
      for (final (senseIndex, sense)
          in (group.senses ?? const <WordSense>[]).indexed)
        '${groupIndex + 1}.${senseIndex + 1}': (
          groupIndex: groupIndex,
          senseIndex: senseIndex,
          line: [
            '[${group.partOfSpeech.code}] ${sense.meaning}',
            if (sense.translations.isNotEmpty)
              '(${sense.translations.join(', ')})',
          ].join(' '),
        ),
  };

  String _message(Word word, WordContext saved, Map<String, _Choice> choices) =>
      [
        'Text: ${saved.context.text}',
        'Picked words: ${_pickedWords(saved)}',
        'Dictionary form: ${word.headword}',
        'Senses:',
        for (final MapEntry(:key, :value) in choices.entries)
          '$key ${value.line}',
      ].join('\n');

  String _pickedWords(WordContext saved) => [
    for (final span in saved.link.spans)
      saved.context.text.substring(span.start, span.end),
  ].join(', ');
}
