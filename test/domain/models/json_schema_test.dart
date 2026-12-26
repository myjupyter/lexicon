import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/domain/models/json_schema.dart';

void main() {
  test('serializes to a JSON Schema map without unset fields', () {
    const schema = JsonSchema.object(
      required: ['status'],
      properties: {
        'status': JsonSchema.string(enumValues: ['ok', 'not_a_word']),
        'senses': JsonSchema.array(
          items: JsonSchema.string(),
          minItems: 1,
          maxItems: 5,
        ),
      },
    );

    expect(schema.toMap(), {
      'type': 'object',
      'required': ['status'],
      'properties': {
        'status': {
          'type': 'string',
          'enum': ['ok', 'not_a_word'],
        },
        'senses': {
          'type': 'array',
          'items': {'type': 'string'},
          'minItems': 1,
          'maxItems': 5,
        },
      },
    });
  });
}
