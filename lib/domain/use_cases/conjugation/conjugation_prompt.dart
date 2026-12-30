import 'package:lexicon/domain/models/conjugation.dart';
import 'package:lexicon/domain/models/json_schema.dart';
import 'package:lexicon/domain/models/language_profile.dart';

class ConjugationPrompt {
  const ConjugationPrompt({required this.studied});

  final LanguageProfile studied;

  ConjugationBuilder get _builder => studied.conjugation!;

  List<TableSpec> get tables => _builder.requestedTables;

  String get systemInstruction => [
    '''
You are a reference grammar of ${studied.name}.

The user sends a ${studied.name} verb with its transcription. Conjugate
it in every tense listed below. When the message says "Which word", several
words share this spelling: conjugate only that one.

Each cell has "text", the complete form as it is said for that person:
${_builder.formRules} When several
forms are accepted, put them in one string separated by " / ".

Each cell also has "transcription": IPA of the whole "text", ${_builder.transcriptionRule}, in slashes. Use
${studied.accent}.

Give both as empty strings for a person that does not exist, as with impersonal and
defective verbs. Never invent forms.

The tenses, each with its persons:''',
    for (final table in tables)
      '- "${table.key}": ${table.name} (${table.persons.join(', ')}).',
  ].join('\n');

  JsonSchema get responseSchema => JsonSchema.object(
    required: [for (final table in tables) table.key],
    properties: {
      for (final table in tables)
        table.key: JsonSchema.object(
          required: table.persons,
          properties: {
            for (final person in table.persons)
              person: const JsonSchema.object(
                required: ['text', 'transcription'],
                properties: {
                  'text': JsonSchema.string(),
                  'transcription': JsonSchema.string(),
                },
              ),
          },
        ),
    },
  );
}
