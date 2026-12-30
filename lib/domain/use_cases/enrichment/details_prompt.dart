import 'package:lexicon/domain/models/details_spec.dart';
import 'package:lexicon/domain/models/json_schema.dart';
import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/domain/models/language_profile.dart';
import 'package:lexicon/domain/use_cases/enrichment/examples.dart';

class DetailsPrompt {
  const DetailsPrompt({
    required this.studied,
    required this.native,
    required this.spec,
  });

  final LanguageProfile studied;
  final Language native;
  final DetailsSpec spec;

  bool get withTranslations => studied.name != native.englishName;

  String get systemInstruction => [
    '''
You are a reference grammar of ${studied.name} for a
${native.englishName}-speaking person.

The user sends a ${studied.name} word with one part of speech and its
transcription. Describe how the word behaves and changes as that part of
speech only. When the message says "Which word", several words share this
spelling: describe only that one.''',
    if (spec.attributes.isNotEmpty) _attributeRules,
    _formRules,
    '\nBe accurate. Never invent forms.',
  ].join('\n');

  String get _attributeRules => [
    '\n"attributes": every one of these, with one of its allowed values.',
    for (final attribute in spec.attributes)
      '- "${attribute.key}": ${attribute.values.join(', ')}.',
  ].join('\n');

  String get _formRules => [
    '\n"forms": the word changed as listed below. Leave out a form that does',
    'not exist for this word. Each form:',
    '- "text": the form itself. When several forms are accepted, put them in',
    '  one string separated by " / ".',
    '- "transcription": IPA of the form, in slashes. Use '
        '${studied.accent}.',
    '- "examples": 2 or 3 natural, everyday ${studied.name} sentences',
    '  at an intermediate level, each using this form.',
    if (withTranslations)
      '  Each example has "translation": a natural ${native.englishName} '
          'translation.'
    else
      '  Do not translate the examples.',
    'The forms:',
    for (final form in spec.forms) '- "${form.key}": ${form.instruction}.',
  ].join('\n');

  JsonSchema get responseSchema => JsonSchema.object(
    required: [if (spec.attributes.isNotEmpty) 'attributes', 'forms'],
    properties: {
      if (spec.attributes.isNotEmpty)
        'attributes': JsonSchema.object(
          required: [for (final attribute in spec.attributes) attribute.key],
          properties: {
            for (final attribute in spec.attributes)
              attribute.key: JsonSchema.string(enumValues: attribute.values),
          },
        ),
      'forms': JsonSchema.object(
        properties: {for (final form in spec.forms) form.key: _formSchema},
      ),
    },
  );

  JsonSchema get _formSchema => JsonSchema.object(
    required: const ['text', 'transcription', 'examples'],
    properties: {
      'text': const JsonSchema.string(),
      'transcription': const JsonSchema.string(),
      'examples': examplesSchema(withTranslations: withTranslations),
    },
  );
}
