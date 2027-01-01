import 'package:lexicon/domain/models/practice.dart';
import 'package:lexicon/domain/use_cases/practice/scoring.dart';

MarkedSense? askedSense(
  List<MarkedSense> marked, {
  required int today,
  required int? checkLearnedDays,
  Set<String> answered = const {},
  bool practisedOnly = false,
}) {
  final practised = marked.where((sense) => sense.progress != null).toList()
    ..sort(_weakestFirst);
  final overdue = practised.where((sense) {
    final progress = sense.progress!;
    return !progress.isLearned && progress.dueDay <= today;
  }).toList()..sort((a, b) => a.progress!.dueDay.compareTo(b.progress!.dueDay));
  return practised.where((sense) => answered.contains(sense.id)).firstOrNull ??
      overdue.firstOrNull ??
      (practisedOnly
          ? null
          : marked.where((sense) => sense.progress == null).firstOrNull) ??
      practised
          .where(
            (sense) => isCheckDue(
              sense.progress!,
              checkLearnedDays: checkLearnedDays,
              today: today,
            ),
          )
          .firstOrNull ??
      practised.firstOrNull;
}

int _weakestFirst(MarkedSense a, MarkedSense b) {
  final byScore = a.progress!.score.compareTo(b.progress!.score);
  return byScore != 0
      ? byScore
      : a.progress!.dueDay.compareTo(b.progress!.dueDay);
}
