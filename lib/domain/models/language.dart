enum Language {
  en('English'),
  ru('Russian');

  const Language(this.englishName);

  final String englishName;

  String get code => name;

  static Language fromCode(String code) => values.byName(code);
}
