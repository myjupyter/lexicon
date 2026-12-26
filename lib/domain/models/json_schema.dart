enum JsonType { object, array, string, boolean }

class JsonSchema {
  const JsonSchema.object({
    required Map<String, JsonSchema> this.properties,
    this.required = const [],
  }) : type = JsonType.object,
       enumValues = null,
       items = null,
       minItems = null,
       maxItems = null;

  const JsonSchema.array({
    required JsonSchema this.items,
    this.minItems,
    this.maxItems,
  }) : type = JsonType.array,
       properties = null,
       required = const [],
       enumValues = null;

  const JsonSchema.boolean()
    : type = JsonType.boolean,
      properties = null,
      required = const [],
      enumValues = null,
      items = null,
      minItems = null,
      maxItems = null;

  const JsonSchema.string({this.enumValues})
    : type = JsonType.string,
      properties = null,
      required = const [],
      items = null,
      minItems = null,
      maxItems = null;

  final JsonType type;
  final Map<String, JsonSchema>? properties;
  final List<String> required;
  final List<String>? enumValues;
  final JsonSchema? items;
  final int? minItems;
  final int? maxItems;

  Map<String, dynamic> toMap() => {
    'type': type.name,
    'properties': ?properties?.map(
      (name, schema) => MapEntry(name, schema.toMap()),
    ),
    if (required.isNotEmpty) 'required': required,
    'enum': ?enumValues,
    'items': ?items?.toMap(),
    'minItems': ?minItems,
    'maxItems': ?maxItems,
  };
}
