import 'package:flutter/foundation.dart';

import 'package:lexicon/domain/models/word_group.dart';

@immutable
class TableSpec {
  const TableSpec(this.key, this.name, this.persons);

  final String key;
  final String name;
  final List<String> persons;
}

typedef ConjugationTables = Map<String, List<WordForm>>;

const absentForm = WordForm(text: '');

String bareTranscription(String transcription) =>
    RegExp('/([^/]+)/').firstMatch(transcription)?.group(1) ??
    transcription.replaceAll('/', '').trim();

@immutable
class Tense {
  const Tense({
    required this.tab,
    required this.group,
    required this.name,
    required this.persons,
    required this.cells,
  });

  final String tab;
  final String group;
  final String name;
  final List<String> persons;
  final List<WordForm> cells;

  @override
  bool operator ==(Object other) =>
      other is Tense &&
      other.tab == tab &&
      other.group == group &&
      other.name == name &&
      listEquals(other.persons, persons) &&
      listEquals(other.cells, cells);

  @override
  int get hashCode => Object.hash(
    tab,
    group,
    name,
    Object.hashAll(persons),
    Object.hashAll(cells),
  );
}

abstract class ConjugationBuilder {
  const ConjugationBuilder();

  List<TableSpec> get requestedTables;

  String get formRules;

  String get transcriptionRule;

  bool covers(GroupDetails details);

  List<Tense> build({
    required String lemma,
    required GroupDetails details,
    String? transcription,
    ConjugationTables fetched = const {},
  });
}
