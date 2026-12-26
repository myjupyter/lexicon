import 'package:flutter/foundation.dart';

import 'word_entry.dart';

@immutable
sealed class AnalysisResult {
  const AnalysisResult();
}

final class Analyzed extends AnalysisResult {
  const Analyzed(this.entry);

  final WordEntry entry;

  @override
  bool operator ==(Object other) => other is Analyzed && other.entry == entry;

  @override
  int get hashCode => entry.hashCode;
}

final class Misspelled extends AnalysisResult {
  const Misspelled(this.suggestion);

  final String suggestion;

  @override
  bool operator ==(Object other) =>
      other is Misspelled && other.suggestion == suggestion;

  @override
  int get hashCode => suggestion.hashCode;
}

final class WrongLanguage extends AnalysisResult {
  const WrongLanguage();

  @override
  bool operator ==(Object other) => other is WrongLanguage;

  @override
  int get hashCode => (WrongLanguage).hashCode;
}

final class NotAWord extends AnalysisResult {
  const NotAWord();

  @override
  bool operator ==(Object other) => other is NotAWord;

  @override
  int get hashCode => (NotAWord).hashCode;
}

final class AlreadySaved extends AnalysisResult {
  const AlreadySaved(this.wordId);

  final String wordId;

  @override
  bool operator ==(Object other) =>
      other is AlreadySaved && other.wordId == wordId;

  @override
  int get hashCode => wordId.hashCode;
}
