import 'package:lexicon/domain/models/conjugation.dart';
import 'package:lexicon/domain/models/word_group.dart';
import 'package:lexicon/domain/use_cases/enrichment/response_json.dart';

class ConjugationParser {
  const ConjugationParser(this.tables);

  static const _absentMarks = {'-', '–', '—'};

  final List<TableSpec> tables;

  ConjugationTables parse(String responseText) {
    final json = decodeResponse(responseText);
    final parsed = {
      for (final table in tables)
        table.key: _parseTable(asObject(json[table.key], table.key), table),
    };
    if (parsed.values.every(
      (cells) => cells.every((cell) => cell.text.isEmpty),
    )) {
      throw const FormatException('No forms');
    }
    return parsed;
  }

  List<WordForm> _parseTable(Map<String, dynamic> json, TableSpec table) => [
    for (final person in table.persons) _parseCell(json[person], person),
  ];

  WordForm _parseCell(Object? value, String person) {
    final json = asObject(value, person);
    final text = json['text'];
    if (text is! String) throw FormatException('Missing person: $person');
    final form = text.trim();
    if (form.isEmpty || _absentMarks.contains(form)) return absentForm;
    return WordForm(
      text: form,
      transcription: asText(json['transcription'], 'transcription'),
    );
  }
}
