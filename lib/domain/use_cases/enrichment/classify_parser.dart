import '../../models/gender.dart';
import '../../models/part_of_speech.dart';
import '../../models/pipeline.dart';
import '../../models/word_group.dart';
import '../../models/word_variant.dart';
import 'classify_prompt.dart';
import 'response_json.dart';

sealed class Classification {
  const Classification();
}

final class ValidWord extends Classification {
  const ValidWord(this.variants);

  final List<WordVariant> variants;
}

final class RejectedInput extends Classification {
  const RejectedInput(this.reason, {this.suggestion});

  final StepError reason;
  final String? suggestion;
}

class ClassifyParser {
  const ClassifyParser({required this.hasNounGender});

  final bool hasNounGender;

  Classification parse(String responseText) {
    final json = decodeResponse(responseText);
    return switch (json['status']) {
      'ok' => ValidWord(_parseVariants(json['variants'])),
      'misspelled' => RejectedInput(
        StepError.misspelled,
        suggestion: asText(json['suggestion'], 'suggestion'),
      ),
      'wrong_language' => const RejectedInput(StepError.wrongLanguage),
      'not_a_word' => const RejectedInput(StepError.notAWord),
      final status => throw FormatException('Unknown status', status),
    };
  }

  List<WordVariant> _parseVariants(Object? value) => [
    for (final item in asList(
      value,
      'variants',
    ).take(ClassifyPrompt.maxVariants))
      _parseVariant(asObject(item, 'variant')),
  ];

  WordVariant _parseVariant(Map<String, dynamic> json) => WordVariant(
    lemma: asText(json['lemma'], 'lemma'),
    hint: asText(json['hint'], 'hint'),
    groups: _parseGroups(json['groups']),
  );

  List<WordGroup> _parseGroups(Object? value) {
    final unique = <(PartOfSpeech, String, Gender?), WordGroup>{};
    for (final item in asList(value, 'groups')) {
      final group = _parseGroup(asObject(item, 'group'));
      unique.putIfAbsent((
        group.partOfSpeech,
        group.transcription,
        group.gender,
      ), () => group);
    }
    return unique.values.take(ClassifyPrompt.maxGroups).toList();
  }

  WordGroup _parseGroup(Map<String, dynamic> json) {
    final partOfSpeech = PartOfSpeech.fromCode(
      asText(json['partOfSpeech'], 'partOfSpeech'),
    );
    return WordGroup(
      partOfSpeech: partOfSpeech,
      transcription: asText(json['transcription'], 'transcription'),
      gender: hasNounGender && partOfSpeech == PartOfSpeech.noun
          ? Gender.fromCode(asText(json['gender'], 'gender'))
          : null,
    );
  }
}
