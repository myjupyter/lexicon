import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/data/services/emoji/picker_emoji_catalog.dart';
import 'package:lexicon/domain/models/emoji_catalog.dart';
import 'package:lexicon/domain/use_cases/emoji/emoji_topics.dart';
import 'package:lexicon/domain/use_cases/emoji/suggest_emoji.dart';

void main() {
  late List<EmojiEntry> catalog;

  setUpAll(() async => catalog = await PickerEmojiCatalog().load());

  for (final name in [
    'travel',
    'Travel',
    'путешествия',
    'Путешествие',
    'My trips',
  ]) {
    test('suggests travel emoji for "$name"', () {
      expect(suggestEmoji(name, catalog), ['✈️', '🧳', '🗺️']);
    });
  }

  test('suggests by a keyword when no topic matches', () {
    expect(suggestEmoji('динозавр', catalog), isNotEmpty);
  });

  for (final name in ['', 'qwzx', 'ab']) {
    test('suggests nothing for "$name"', () {
      expect(suggestEmoji(name, catalog), isEmpty);
    });
  }

  test('does not take a short topic word for a part of another', () {
    expect(suggestEmoji('catalogue', catalog), isNot(contains('🐱')));
  });

  test('suggests at most three', () {
    expect(suggestEmoji('travel food music', catalog), hasLength(3));
  });

  test('keeps only what the catalogue has', () {
    expect(suggestEmoji('travel', [EmojiEntry('🧳', const [])]), ['🧳']);
  });

  test('uses glyphs that the catalogue knows', () {
    final known = {for (final entry in catalog) entry.glyph};

    expect([
      for (final (_, glyphs) in emojiTopics)
        ...glyphs.where((glyph) => !known.contains(glyph)),
    ], isEmpty);
  });
}
