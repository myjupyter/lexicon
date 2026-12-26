import '../../models/conjugation.dart';
import '../../models/json_schema.dart';
import '../../models/language.dart';

class ConjugationPrompt {
  const ConjugationPrompt({required this.studied, required this.tables});

  final Language studied;
  final List<TableSpec> tables;

  String get systemInstruction => [
    '''
You are a reference grammar of ${studied.englishName}.

The user sends a ${studied.englishName} verb with its transcription. Conjugate
it in every tense listed below. When the message says "Which word", several
words share this spelling: conjugate only that one.

Each cell is the complete form as it is said for that person:
- with the subject pronoun, elided where required ("j'aime", "je hais");
- with the reflexive pronoun of a pronominal verb ("tu te souviens");
- in the imperative, without a subject pronoun ("aime", "souviens-toi");
- in the subjunctive, without "que".
Use "il" for the third person singular and "ils" for the plural. When several
forms are accepted, put them in one string separated by " / ".

Give an empty string for a person that does not exist, as with impersonal and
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
              person: const JsonSchema.string(),
          },
        ),
    },
  );
}
