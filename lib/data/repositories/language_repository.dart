import 'dart:async';

import 'package:flutter/foundation.dart' show listEquals;
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/domain/models/language_level.dart';
import 'package:lexicon/domain/models/language_selection.dart';

class LanguageRepository {
  LanguageRepository(this._preferences);

  static const _studiedEntry = 'studied_langs';
  static const _activeEntry = 'active_lang';
  static const _levelEntryPrefix = 'level_';

  final SharedPreferencesAsync _preferences;
  final _changes = StreamController<LanguageSelection>.broadcast();
  final _studiedChanges = StreamController<void>.broadcast();

  Stream<LanguageSelection> get changes => _changes.stream;

  Stream<void> get studiedChanges => _studiedChanges.stream;

  Future<LanguageSelection> selection() async {
    final codes = await _preferences.getStringList(_studiedEntry) ?? const [];
    final studied = [for (final code in codes) Language.fromCode(code)];
    if (studied.isEmpty) return const LanguageSelection();
    final activeCode = await _preferences.getString(_activeEntry);
    return LanguageSelection(
      studied: studied,
      active: _activeAmong(
        studied,
        activeCode == null ? null : Language.fromCode(activeCode),
      ),
      levels: await _levelsOf(studied),
    );
  }

  Future<Set<Language>> hidden() async => Language.studiable.toSet().difference(
    (await selection()).studied.toSet(),
  );

  Future<void> choose(Set<Language> languages) async {
    final studied = [
      for (final language in Language.studiable)
        if (languages.contains(language)) language,
    ];
    if (studied.isEmpty || studied.length != languages.length) {
      throw ArgumentError.value(languages, 'languages', 'cannot be studied');
    }
    final previous = await selection();
    final active = _activeAmong(studied, previous.active);
    await _preferences.setStringList(_studiedEntry, [
      for (final language in studied) language.code,
    ]);
    await _preferences.setString(_activeEntry, active.code);
    await _announceSelection();
    if (!listEquals(previous.studied, studied)) _studiedChanges.add(null);
  }

  Future<void> activate(Language language) async {
    await _requireStudied(language);
    await _preferences.setString(_activeEntry, language.code);
    await _announceSelection();
  }

  Future<void> setLevel(Language language, LanguageLevel? level) async {
    await _requireStudied(language);
    final entry = '$_levelEntryPrefix${language.code}';
    if (level == null) {
      await _preferences.remove(entry);
    } else {
      await _preferences.setString(entry, level.name);
    }
    await _announceSelection();
  }

  Future<void> _requireStudied(Language language) async {
    if (!(await selection()).studied.contains(language)) {
      throw ArgumentError.value(language, 'language', 'is not studied');
    }
  }

  Future<void> _announceSelection() async => _changes.add(await selection());

  Future<Map<Language, LanguageLevel>> _levelsOf(
    List<Language> languages,
  ) async {
    final levels = <Language, LanguageLevel>{};
    for (final language in languages) {
      final name = await _preferences.getString(
        '$_levelEntryPrefix${language.code}',
      );
      if (name != null) levels[language] = LanguageLevel.values.byName(name);
    }
    return levels;
  }

  Language _activeAmong(List<Language> studied, Language? preferred) =>
      studied.contains(preferred) ? preferred! : studied.first;
}
