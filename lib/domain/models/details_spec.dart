class AttributeSpec {
  const AttributeSpec(this.key, this.labels);

  final String key;
  final Map<String, String> labels;

  List<String> get values => labels.keys.toList();
}

class FormSpec {
  const FormSpec(this.key, this.label, this.instruction);

  final String key;
  final String label;
  final String instruction;
}

class DetailsSpec {
  const DetailsSpec({this.attributes = const [], this.forms = const []});

  final List<AttributeSpec> attributes;
  final List<FormSpec> forms;

  List<String> attributeSummary(Map<String, String> values) => [
    for (final MapEntry(:key, :value) in values.entries)
      _attributeLabel(key, value) ?? value,
  ];

  String formLabel(String key) {
    for (final form in forms) {
      if (form.key == key) return form.label;
    }
    return key;
  }

  String? _attributeLabel(String key, String value) {
    for (final attribute in attributes) {
      if (attribute.key == key) return attribute.labels[value];
    }
    return null;
  }
}

const counterpartForm = FormSpec(
  'counterpart',
  'Counterpart',
  'the noun for the same role or animal of the other gender',
);
