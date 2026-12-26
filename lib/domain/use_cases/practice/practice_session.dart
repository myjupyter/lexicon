import 'dart:collection';

import '../../models/practice.dart';
import 'portion.dart';
import 'practice.dart';

typedef SessionTurn = ({String wordId, bool isSecondLook});

typedef SessionSummary = ({int full, int helped, int failed});

class PracticeSession {
  PracticeSession(List<String> wordIds, {required this._kind})
    : total = wordIds.length,
      _turns = Queue.of([
        for (final wordId in wordIds) (wordId: wordId, isSecondLook: false),
      ]);

  final SessionKind _kind;
  final int total;
  final Queue<SessionTurn> _turns;
  final _firstScores = <int>[];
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
    if (!turn.isSecondLook) _firstScores.add(result.scoreHalves);
    if (needsSecondLook(result, modeOf(turn))) {
      _turns.add((wordId: turn.wordId, isSecondLook: true));
    }
  }

  SessionSummary get summary {
    int count(int scoreHalves) =>
        _firstScores.where((score) => score == scoreHalves).length;
    return (full: count(2), helped: count(1), failed: count(0));
  }
}
