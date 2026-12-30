import 'package:emoji_picker_flutter/emoji_picker_flutter.dart';

import 'package:lexicon/domain/models/emoji_catalog.dart';

typedef EmojiSupportFilter = Future<List<CategoryEmoji>> Function(
  List<CategoryEmoji> set,
);

class PickerEmojiCatalog implements EmojiCatalog {
  PickerEmojiCatalog({EmojiSupportFilter? onlySupported})
    : _onlySupported = onlySupported ?? EmojiPickerUtils().filterUnsupported;

  static const _sets = [emojiSetEnglish, emojiSetRussian, emojiSetFrance];

  final EmojiSupportFilter _onlySupported;
  late final Future<List<EmojiEntry>> _entries = _merge();

  @override
  Future<List<EmojiEntry>> load() => _entries;

  Future<List<EmojiEntry>> _merge() async {
    final keywords = <String, List<String>>{};
    for (final set in _sets) {
      for (final category in await _onlySupported(set)) {
        for (final emoji in category.emoji) {
          (keywords[emoji.emoji] ??= []).addAll(emoji.keywords);
        }
      }
    }
    return [
      for (final MapEntry(:key, :value) in keywords.entries)
        EmojiEntry(key, value),
    ];
  }
}
