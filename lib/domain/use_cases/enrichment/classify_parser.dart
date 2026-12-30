import 'package:lexicon/domain/models/gender.dart';
import 'package:lexicon/domain/models/language_profile.dart';
import 'package:lexicon/domain/models/part_of_speech.dart';
import 'package:lexicon/domain/models/pipeline.dart';
import 'package:lexicon/domain/models/word_group.dart';
import 'package:lexicon/domain/models/word_variant.dart';
import 'package:lexicon/domain/use_cases/enrichment/classify_prompt.dart';
import 'package:lexicon/domain/use_cases/enrichment/response_json.dart';

sealed class Classification {
  const Classification();
}

final class ValidWord extends Classification {
  const ValidWord(this.variants);

  final List<WordVariant> variants;

  WordVariant? get chosen {
    if (variants.length == 1) return variants.single;
    final used = variants.where((variant) => variant.usedInText).toList();
    return used.length == 1 ? used.single : null;
  }

  ValidWord withoutTextMarks() => ValidWord([
    for (final variant in variants)
      WordVariant(
        lemma: variant.lemma,
        hint: variant.hint,
        groups: variant.groups,
      ),
  ]);
}

final class RejectedInput extends Classification {
  const RejectedInput(this.reason, {this.suggestion});

  final StepError reason;
  final String? suggestion;
}

class ClassifyParser {
  const ClassifyParser(this.studied);

  final LanguageProfile studied;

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
    usedInText: json['usedInText'] == true,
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
    final partOfSpeech = _parsePartOfSpeech(json['partOfSpeech']);
    return WordGroup(
      partOfSpeech: partOfSpeech,
      transcription: asText(json['transcription'], 'transcription'),
      gender: studied.hasNounGender && partOfSpeech == PartOfSpeech.noun
          ? _parseGender(json['gender'])
          : null,
    );
  }

  PartOfSpeech _parsePartOfSpeech(Object? value) {
    final partOfSpeech = PartOfSpeech.fromCode(asText(value, 'partOfSpeech'));
    return studied.partsOfSpeech.contains(partOfSpeech)
        ? partOfSpeech
        : throw FormatException('Unexpected part of speech', value);
  }

  Gender _parseGender(Object? value) {
    final gender = Gender.fromCode(asText(value, 'gender'));
    return studied.genders.contains(gender)
        ? gender
        : throw FormatException('Unexpected gender', value);
  }
}
