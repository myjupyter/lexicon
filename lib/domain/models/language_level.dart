enum LanguageLevel {
  a1('A1'),
  a1Plus('A1+'),
  a2('A2'),
  a2Plus('A2+'),
  b1('B1'),
  b1Plus('B1+'),
  b2('B2'),
  b2Plus('B2+'),
  c1('C1'),
  c1Plus('C1+'),
  c2('C2');

  const LanguageLevel(this.label);

  static final bases = [
    for (final level in values)
      if (!level.isPlus) level,
  ];

  final String label;

  bool get isPlus => label.endsWith('+');

  LanguageLevel get base => isPlus ? values[index - 1] : this;

  LanguageLevel? get plus {
    if (isPlus) return this;
    if (this == values.last) return null;
    return values[index + 1];
  }
}
