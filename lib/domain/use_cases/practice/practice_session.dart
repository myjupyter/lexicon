import 'dart:collection';

import 'package:lexicon/domain/models/practice.dart';
import 'package:lexicon/domain/use_cases/practice/portion.dart';
import 'package:lexicon/domain/use_cases/practice/practice.dart';

typedef SessionTurn = ({String wordId, bool isSecondLook});

typedef SessionSummary = ({
  List<String> full,
  List<String> helped,
  List<String> failed,
});

class PracticeSession {
  PracticeSession(List<String> wordIds, {required this._kind})
    : total = wordIds.length,
      _turns = Queue.of([
        for (final wordId in wordIds) (wordId: wordId, isSecondLook: false),
      ]);

  final SessionKind _kind;
  final int total;
  final Queue<SessionTurn> _turns;
  final _firstScores = <({String wordId, int scoreHalves})>[];
  int _number = 0;

  SessionTurn? next() => _turns.isEmpty ? null : _turns.removeFirst();

  int show(SessionTurn turn) => turn.isSecondLook ? _number : ++_number;

  PracticeMode modeOf(SessionTurn turn) {
    if (turn.isSecondLook) return PracticeMode.secondLook;
    return switch (_kind) {
      SessionKind.today => PracticeMode.portion,
      SessionKind.extra => PracticeMode.extra,
      SessionKind.repeat => PracticeMode.repeat,
    };
  }

  void record(SessionTurn turn, ReviewResult result) {
    if (!turn.isSecondLook) {
      _firstScores.add((wordId: turn.wordId, scoreHalves: result.scoreHalves));
    }
    if (needsSecondLook(result, modeOf(turn))) {
      _turns.add((wordId: turn.wordId, isSecondLook: true));
    }
  }

  SessionSummary get summary {
    List<String> scored(int scoreHalves) => [
      for (final score in _firstScores)
        if (score.scoreHalves == scoreHalves) score.wordId,
    ];
    return (full: scored(2), helped: scored(1), failed: scored(0));
  }
}
