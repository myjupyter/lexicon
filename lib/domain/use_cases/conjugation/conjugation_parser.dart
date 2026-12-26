import '../../models/conjugation.dart';
import '../enrichment/response_json.dart';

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
    if (parsed.values.every((cells) => cells.every((cell) => cell.isEmpty))) {
      throw const FormatException('No forms');
    }
    return parsed;
  }

  List<String> _parseTable(Map<String, dynamic> json, TableSpec table) => [
    for (final person in table.persons) _parseCell(json[person], person),
  ];

  String _parseCell(Object? value, String person) {
    if (value is! String) throw FormatException('Missing person: $person');
    final cell = value.trim();
    return _absentMarks.contains(cell) ? '' : cell;
  }
}
