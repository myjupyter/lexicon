import 'package:lexicon/domain/models/gap_task.dart';
import 'package:lexicon/domain/use_cases/enrichment/response_json.dart';
import 'package:lexicon/domain/use_cases/practice/answer_check.dart';

const _distractorCount = 3;
final _gaps = RegExp('_{2,}');

List<GapTask> parseGapTasks(
  String responseText, {
  required List<AskedWord> asked,
}) {
  final items = asList(decodeResponse(responseText)['tasks'], 'tasks', min: 0);
  final tasks = <String, GapTask>{};
  for (final item in items) {
    if (item is! Map) continue;
    final index = int.tryParse('${item['id']}');
    if (index == null || index < 1 || index > asked.length) continue;
    final word = asked[index - 1];
    if (_usableTask(word, item) case final task?) {
      tasks.putIfAbsent(word.wordId, () => task);
    }
  }
  return [for (final (:wordId, senseId: _) in asked) ?tasks[wordId]];
}

GapTask? _usableTask(AskedWord word, Map<dynamic, dynamic> item) {
  final sentence = _text(item['sentence']);
  final answer = _text(item['answer']);
  final distractors = item['distractors'];
  if (sentence == null || answer == null || distractors is! List) return null;
  if (_gaps.allMatches(sentence).length != 1) return null;
  if (_appearsIn(sentence, answer)) return null;
  final options = [for (final each in distractors) ?_text(each)];
  final distinct = {answer, ...options}.map(normalizeAnswer).toSet();
  if (options.length != _distractorCount ||
      distinct.length != _distractorCount + 1) {
    return null;
  }
  return GapTask(
    wordId: word.wordId,
    senseId: word.senseId,
    sentence: sentence.replaceFirst(_gaps, sentenceGap),
    answer: answer,
    distractors: options,
    translation: _text(item['translation']),
  );
}

String? _text(Object? value) =>
    value is String && value.trim().isNotEmpty ? value.trim() : null;

bool _appearsIn(String sentence, String answer) => RegExp(
  '(?<![\\p{L}\\p{M}])${RegExp.escape(normalizeAnswer(answer))}'
  '(?![\\p{L}\\p{M}])',
  unicode: true,
).hasMatch(normalizeAnswer(sentence));
