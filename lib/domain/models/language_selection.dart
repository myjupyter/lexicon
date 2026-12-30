import 'package:flutter/foundation.dart' show immutable, listEquals, mapEquals;

import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/domain/models/language_level.dart';

@immutable
class LanguageSelection {
  const LanguageSelection({
    this.studied = const [],
    this.active,
    this.levels = const {},
  });

  final List<Language> studied;
  final Language? active;
  final Map<Language, LanguageLevel> levels;

  @override
  bool operator ==(Object other) =>
      other is LanguageSelection &&
      listEquals(other.studied, studied) &&
      other.active == active &&
      mapEquals(other.levels, levels);

  @override
  int get hashCode => Object.hash(
    Object.hashAll(studied),
    active,
    Object.hashAll([for (final language in studied) levels[language]]),
  );
}
