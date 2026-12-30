import 'package:lexicon/utils/search_key.dart';
import 'package:lexicon/domain/models/emoji_catalog.dart';
import 'package:lexicon/domain/use_cases/emoji/emoji_topics.dart';

const _suggestionCount = 3;
const _shortestPrefixStem = 4;
const _shortestKeyword = 3;

final _wordBreak = RegExp(r'[^\p{L}\p{N}]+', unicode: true);

List<String> suggestEmoji(String name, List<EmojiEntry> catalog) {
  final words = foldForSearch(name)
      .split(_wordBreak)
      .where((word) => word.isNotEmpty)
      .toList();
  final drawable = {for (final entry in catalog) entry.glyph};
  final suggestions = <String>{
    for (final (stems, glyphs) in emojiTopics)
      if (_isAbout(words, stems)) ...glyphs.where(drawable.contains),
  };
  final keywords = words.where((word) => word.length >= _shortestKeyword);
  for (final entry in catalog) {
    if (suggestions.length >= _suggestionCount) break;
    if (keywords.any(entry.hasWord)) suggestions.add(entry.glyph);
  }
  return suggestions.take(_suggestionCount).toList();
}

bool _isAbout(List<String> words, String stems) => stems
    .split(' ')
    .any(
      (stem) => words.any(
        (word) => stem.length < _shortestPrefixStem
            ? word == stem || word == '${stem}s'
            : word.startsWith(stem),
      ),
    );
