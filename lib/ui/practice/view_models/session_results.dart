typedef SummaryWord = ({String wordId, String headword});

abstract interface class SessionResults {
  List<SummaryWord> get full;
  List<SummaryWord> get helped;
  List<SummaryWord> get failed;
}
