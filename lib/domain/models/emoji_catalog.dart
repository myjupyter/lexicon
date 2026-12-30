import 'package:lexicon/utils/search_key.dart';

const featuredEmoji = [
  '✈️',
  '🧳',
  '🗺️',
  '🏖️',
  '🚆',
  '🚗',
  '📚',
  '🎓',
  '💼',
  '💻',
  '🏠',
  '🛋️',
  '🍎',
  '🍞',
  '☕',
  '🍽️',
  '🐶',
  '🐱',
  '🌳',
  '🌸',
  '⚽',
  '🎵',
  '🎬',
  '❤️',
  '⭐',
  '👕',
  '🩺',
  '💰',
  '🛒',
  '🕒',
];

class EmojiEntry {
  EmojiEntry(this.glyph, Iterable<String> keywords)
    : keywords = {for (final keyword in keywords) foldForSearch(keyword.trim())}
        ..remove('');

  final String glyph;
  final Set<String> keywords;

  static final _wordBreak = RegExp(r'[\s:,()\-]+');

  late final Set<String> _words = {
    for (final keyword in keywords) ...keyword.split(_wordBreak),
  };

  bool matches(String query) =>
      foldForSearch(query)
          .split(_wordBreak)
          .every((term) => _words.any((word) => word.startsWith(term)));

  bool hasWord(String word) => _words.contains(word);
}

abstract interface class EmojiCatalog {
  Future<List<EmojiEntry>> load();
}
