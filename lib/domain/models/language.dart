enum Language {
  en('English'),
  fr('French'),
  ru('Russian');

  const Language(this.englishName);

  static const studiable = [en, fr];

  final String englishName;

  String get code => name;

  static Language fromCode(String code) => values.byName(code);
}
