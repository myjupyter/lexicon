class AttributeSpec {
  const AttributeSpec(this.key, this.values);

  final String key;
  final List<String> values;
}

class FormSpec {
  const FormSpec(this.key, this.instruction);

  final String key;
  final String instruction;
}

class DetailsSpec {
  const DetailsSpec({this.attributes = const [], required this.forms});

  final List<AttributeSpec> attributes;
  final List<FormSpec> forms;
}
