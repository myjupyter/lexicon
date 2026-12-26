const _attributeLabels = {
  'type': {'regular': 'regular', 'irregular': 'irregular', 'modal': 'modal'},
  'transitivity': {
    'transitive': 'transitive',
    'intransitive': 'intransitive',
    'both': 'transitive and intransitive',
  },
  'countability': {
    'countable': 'countable',
    'uncountable': 'uncountable',
    'both': 'countable and uncountable',
  },
  'group': {
    'first': 'first group',
    'second': 'second group',
    'third': 'third group',
  },
  'auxiliary': {
    'avoir': 'with avoir',
    'être': 'with être',
    'both': 'with avoir or être',
  },
  'pronominal': {'yes': 'pronominal', 'no': 'not pronominal'},
};

const _formLabels = {
  'past': 'Past',
  'past_participle': 'Past participle',
  'present_participle': 'Present participle',
  'third_person': 'Third person',
  'ing': '-ing form',
  'plural': 'Plural',
  'counterpart': 'Counterpart',
  'comparative': 'Comparative',
  'superlative': 'Superlative',
  'masculine_singular': 'Masculine singular',
  'feminine_singular': 'Feminine singular',
  'masculine_plural': 'Masculine plural',
  'feminine_plural': 'Feminine plural',
};

String? attributeLabel(String key, String value) =>
    _attributeLabels[key]?[value];

List<String> attributeSummary(Map<String, String> attributes) => [
  for (final MapEntry(:key, :value) in attributes.entries)
    attributeLabel(key, value) ?? value,
];

String? formLabel(String key) => _formLabels[key];
