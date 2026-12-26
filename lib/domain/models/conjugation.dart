import 'package:flutter/foundation.dart';

import 'word_group.dart';

enum Mood { indicative, conditional, subjunctive, imperative }

@immutable
class TableSpec {
  const TableSpec(this.key, this.name, this.persons);

  final String key;
  final String name;
  final List<String> persons;
}

typedef ConjugationTables = Map<String, List<String>>;

@immutable
class Tense {
  const Tense(this.mood, this.name, this.cells);

  final Mood mood;
  final String name;
  final List<String> cells;

  @override
  bool operator ==(Object other) =>
      other is Tense &&
      other.mood == mood &&
      other.name == name &&
      listEquals(other.cells, cells);

  @override
  int get hashCode => Object.hash(mood, name, Object.hashAll(cells));
}

abstract class ConjugationBuilder {
  const ConjugationBuilder();

  List<TableSpec> get requestedTables;

  bool covers(GroupDetails details);

  List<Tense> build({
    required String lemma,
    required GroupDetails details,
    ConjugationTables fetched = const {},
  });
}
