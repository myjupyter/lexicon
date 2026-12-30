import 'package:lexicon/domain/models/json_schema.dart';

Map<String, dynamic> toStrictSchema(
  JsonSchema schema, {
  bool isNullable = false,
}) => {
  'type': isNullable ? [schema.type.name, 'null'] : schema.type.name,
  if (schema.properties case final properties?) ...{
    'properties': properties.map(
      (name, property) => MapEntry(
        name,
        toStrictSchema(property, isNullable: !schema.required.contains(name)),
      ),
    ),
    'required': properties.keys.toList(),
    'additionalProperties': false,
  },
  if (schema.enumValues case final values?)
    'enum': [...values, if (isNullable) null],
  if (schema.items case final items?) 'items': toStrictSchema(items),
  'minItems': ?schema.minItems,
  'maxItems': ?schema.maxItems,
};
