import 'dart:async';

import 'package:flutter/foundation.dart' show listEquals;
import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/models/language.dart';
import '../../domain/models/language_selection.dart';

class LanguageRepository {
  LanguageRepository(this._preferences);

  static const _studiedEntry = 'studied_langs';
  static const _activeEntry = 'active_lang';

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
    _changes.add(LanguageSelection(studied: studied, active: active));
    if (!listEquals(previous.studied, studied)) _studiedChanges.add(null);
  }

  Future<void> activate(Language language) async {
    final studied = (await selection()).studied;
    if (!studied.contains(language)) {
      throw ArgumentError.value(language, 'language', 'is not studied');
    }
    await _preferences.setString(_activeEntry, language.code);
    _changes.add(LanguageSelection(studied: studied, active: language));
  }

  Language _activeAmong(List<Language> studied, Language? preferred) =>
      studied.contains(preferred) ? preferred! : studied.first;
}
