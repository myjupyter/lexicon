import '../../models/part_of_speech.dart';
import '../../models/pipeline.dart';
import '../../models/word_group.dart';
import 'classify_prompt.dart';
import 'response_json.dart';

sealed class Classification {
  const Classification();
}

final class ValidWord extends Classification {
  const ValidWord({required this.lemma, required this.groups});

  final String lemma;
  final List<WordGroup> groups;
}

final class RejectedInput extends Classification {
  const RejectedInput(this.reason, {this.suggestion});

  final StepError reason;
  final String? suggestion;
}

class ClassifyParser {
  const ClassifyParser();

  Classification parse(String responseText) {
    final json = decodeResponse(responseText);
    return switch (json['status']) {
      'ok' => ValidWord(
        lemma: asText(json['lemma'], 'lemma'),
        groups: _parseGroups(json['groups']),
      ),
      'misspelled' => RejectedInput(
        StepError.misspelled,
        suggestion: asText(json['suggestion'], 'suggestion'),
      ),
      'wrong_language' => const RejectedInput(StepError.wrongLanguage),
      'not_a_word' => const RejectedInput(StepError.notAWord),
      final status => throw FormatException('Unknown status', status),
    };
  }

  List<WordGroup> _parseGroups(Object? value) {
    final unique = <(PartOfSpeech, String), WordGroup>{};
    for (final item in asList(value, 'groups')) {
      final json = asObject(item, 'group');
      final group = WordGroup(
        partOfSpeech: PartOfSpeech.fromCode(
          asText(json['partOfSpeech'], 'partOfSpeech'),
        ),
        transcription: asText(json['transcription'], 'transcription'),
      );
      unique.putIfAbsent((
        group.partOfSpeech,
        group.transcription,
      ), () => group);
    }
    return unique.values.take(ClassifyPrompt.maxGroups).toList();
  }
}
