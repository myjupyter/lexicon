import '../../domain/models/language.dart';

extension LanguageLabels on Language {
  String get flag => switch (this) {
    Language.en => '🇺🇸',
    Language.fr => '🇫🇷',
    Language.ru => '🇷🇺',
  };

  String get accentLabel => switch (this) {
    Language.en => 'US',
    Language.fr => 'FR',
    Language.ru => 'RU',
  };

  String get endonym => switch (this) {
    Language.en => 'English',
    Language.fr => 'Français',
    Language.ru => 'Русский',
  };
}
