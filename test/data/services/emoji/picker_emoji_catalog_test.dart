import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/data/services/emoji/picker_emoji_catalog.dart';
import 'package:lexicon/domain/models/emoji_catalog.dart';

void main() {
  late List<EmojiEntry> entries;

  setUpAll(() async => entries = await PickerEmojiCatalog().load());

  List<String> search(String query) => [
    for (final entry in entries)
      if (entry.matches(query)) entry.glyph,
  ];

  for (final query in ['чемодан', 'luggage', 'valise', 'ЧЕМОД', 'Lugg']) {
    test('finds the suitcase by "$query"', () {
      expect(search(query), contains('🧳'));
    });
  }

  test('finds a French name typed without accents', () {
    expect(search('etoile'), contains('⭐'));
    expect(search('étoile'), contains('⭐'));
  });

  test('lists every glyph once', () {
    final glyphs = [for (final entry in entries) entry.glyph];

    expect(glyphs.toSet(), hasLength(glyphs.length));
    expect(glyphs.length, greaterThan(1500));
  });

  test('has every featured emoji', () {
    final glyphs = {for (final entry in entries) entry.glyph};

    expect(featuredEmoji, hasLength(30));
    expect(featuredEmoji.where((glyph) => !glyphs.contains(glyph)), isEmpty);
  });

  test('leaves out what the device cannot draw', () async {
    final catalog = PickerEmojiCatalog(
      onlySupported: (set) async => [
        for (final category in set)
          category.copyWith(
            emoji: [
              for (final emoji in category.emoji)
                if (emoji.emoji != '🧳') emoji,
            ],
          ),
      ],
    );

    final glyphs = [for (final entry in await catalog.load()) entry.glyph];

    expect(glyphs, isNot(contains('🧳')));
    expect(glyphs, contains('✈️'));
  });
}
