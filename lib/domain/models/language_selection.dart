import 'package:flutter/foundation.dart' show immutable, listEquals;

import 'language.dart';

@immutable
class LanguageSelection {
  const LanguageSelection({this.studied = const [], this.active});

  final List<Language> studied;
  final Language? active;

  @override
  bool operator ==(Object other) =>
      other is LanguageSelection &&
      listEquals(other.studied, studied) &&
      other.active == active;

  @override
  int get hashCode => Object.hash(Object.hashAll(studied), active);
}
