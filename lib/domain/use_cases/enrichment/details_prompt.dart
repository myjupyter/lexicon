import '../../models/details_spec.dart';
import '../../models/json_schema.dart';
import '../../models/language.dart';

class DetailsPrompt {
  const DetailsPrompt({required this.studied, required this.spec});

  final Language studied;
  final DetailsSpec spec;

  String get systemInstruction => [
    '''
You are a reference grammar of ${studied.englishName}.

The user sends a ${studied.englishName} word with one part of speech and its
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
    '\n"forms": the word changed as described. Leave out a form that does not',
    'exist for this word. When several forms are accepted, put them in one',
    'string separated by " / ".',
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
        properties: {
          for (final form in spec.forms) form.key: const JsonSchema.string(),
        },
      ),
    },
  );
}
