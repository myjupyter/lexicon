import 'dart:async';
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/domain/models/text_draft.dart';

/// Unfinished input of the add-word window, kept on this device only.
class DraftRepository {
  DraftRepository(this._preferences);

  final SharedPreferencesAsync _preferences;
  Future<void>? _lastOperation;

  static String _wordEntry(Language language) => 'draft_word_${language.code}';

  static String _textEntry(Language language) => 'draft_text_${language.code}';

  Future<String> word(Language language) => _inOrder(
    () async => await _preferences.getString(_wordEntry(language)) ?? '',
  );

  Future<void> saveWord(Language language, String word) => _inOrder(
    () => word.isEmpty
        ? _preferences.remove(_wordEntry(language))
        : _preferences.setString(_wordEntry(language), word),
  );

  Future<TextDraft> textDraft(Language language) => _inOrder(
    () async => _decode(await _preferences.getString(_textEntry(language))),
  );

  Future<void> saveTextDraft(Language language, TextDraft draft) => _inOrder(
    () => draft.isEmpty
        ? _preferences.remove(_textEntry(language))
        : _preferences.setString(_textEntry(language), _encode(draft)),
  );

  Future<T> _inOrder<T>(Future<T> Function() operation) {
    final result = switch (_lastOperation) {
      null => operation(),
      final previous => previous.then((_) => operation()),
    };
    _lastOperation = result.then((_) {}, onError: (_) {});
    return result;
  }

  String _encode(TextDraft draft) => jsonEncode({
    'text': draft.text,
    'confirmedText': draft.confirmedText,
    'items': [for (final item in draft.items) item.toList()],
    'open': draft.open.toList(),
    if (draft.translation case final translation?)
      'translation': {
        'text': translation.text,
        'native': translation.native.code,
      },
    'isSelecting': draft.isSelecting,
  });

  TextDraft _decode(String? entry) {
    if (entry == null) return const TextDraft();
    final Object? json;
    try {
      json = jsonDecode(entry);
    } on FormatException {
      return const TextDraft();
    }
    if (json case {
      'text': final String text,
      'confirmedText': final String? confirmedText,
      'items': final List<Object?> items,
      'open': final List<Object?> open,
      'isSelecting': final bool isSelecting,
    }) {
      return TextDraft(
        text: text,
        confirmedText: confirmedText,
        items: [
          for (final item in items)
            if (item is List<Object?>) item.whereType<int>().toSet(),
        ],
        open: open.whereType<int>().toSet(),
        translation: switch (json) {
          {
            'translation': {
              'text': final String text,
              'native': final String native,
            },
          }
              when Language.values.any((each) => each.code == native) =>
            (text: text, native: Language.fromCode(native)),
          _ => null,
        },
        isSelecting: isSelecting,
      );
    }
    return const TextDraft();
  }
}
