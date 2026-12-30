import 'package:flutter/foundation.dart';

import 'package:lexicon/domain/models/language.dart';

/// What was left on the way from a text to its words.
@immutable
class TextDraft {
  const TextDraft({
    this.text = '',
    this.confirmedText,
    this.items = const [],
    this.open = const {},
    this.translation,
    this.isSelecting = false,
  });

  /// The content of the text field, which may differ from [confirmedText].
  final String text;

  /// The text that [items], [open] and [translation] belong to.
  final String? confirmedText;
  final List<Set<int>> items;
  final Set<int> open;
  final ({String text, Language native})? translation;
  final bool isSelecting;

  bool get isEmpty => text.isEmpty && confirmedText == null;

  @override
  bool operator ==(Object other) =>
      other is TextDraft &&
      other.text == text &&
      other.confirmedText == confirmedText &&
      listEquals(
        [for (final item in other.items) _ordered(item)],
        [for (final item in items) _ordered(item)],
      ) &&
      setEquals(other.open, open) &&
      other.translation == translation &&
      other.isSelecting == isSelecting;

  static String _ordered(Set<int> item) => (item.toList()..sort()).join(',');

  @override
  int get hashCode => Object.hash(
    text,
    confirmedText,
    Object.hashAll(items.map(_ordered)),
    translation,
    isSelecting,
  );
}
