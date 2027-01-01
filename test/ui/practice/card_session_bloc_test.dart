import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/domain/models/practice.dart';
import 'package:lexicon/domain/models/word.dart';
import 'package:lexicon/domain/use_cases/practice/practice.dart';
import 'package:lexicon/ui/practice/view_models/card_session_bloc.dart';

import '../../../testing/fakes.dart';
import '../../../testing/sample_words.dart';

void main() {
  late FakePracticeRepository repository;

  Future<CardSessionBloc> start({
    int words = 5,
    int portion = 2,
    SessionKind kind = SessionKind.today,
  }) async {
    final saved = FakeWordRepository([
      for (var i = words - 1; i >= 0; i--) SavedWord(word: numberedWord(i)),
    ]);
    repository = FakePracticeRepository(saved);
    repository.savedSettings[(
      ExerciseType.cards,
      Language.en,
    )] = PracticeSettings(
      exercise: ExerciseType.cards,
      language: Language.en,
      batchSize: portion,
    );
    final bloc = CardSessionBloc(
      practice: fakePractice(repository),
      reviews: fakeReviews(saved, repository),
      words: saved,
      language: Language.en,
      kind: kind,
      random: Random(1),
    );
    addTearDown(bloc.close);
    bloc.add(const CardSessionRequested());
    await pumpEventQueue();
    return bloc;
  }

  Future<CardSessionState> send(
    CardSessionBloc bloc,
    CardSessionEvent event,
  ) async {
    bloc.add(event);
    await pumpEventQueue();
    return bloc.state;
  }

  CardSessionCard cardOf(CardSessionState state) => state as CardSessionCard;

  test('saves each answer and shows the summary', () async {
    final bloc = await start();

    await send(bloc, const AnswerChecked('word0'));
    expect(repository.events.single.result, ReviewResult.typed);
    expect(repository.events.single.mode, PracticeMode.portion);
    await send(bloc, const NextCardRequested());
    await send(bloc, const HintRequested(''));
    await send(bloc, const AnswerChecked('word1'));

    expect(
      await send(bloc, const NextCardRequested()),
      isA<CardSessionSummary>()
          .having((s) => s.full.single.headword, 'full', 'word0')
          .having((s) => s.helped.single.headword, 'helped', 'word1'),
    );
  });

  test('keeps a wrong input unscored', () async {
    final bloc = await start();

    final card = cardOf(await send(bloc, const AnswerChecked('wrong')));

    expect(card.isWrong, isTrue);
    expect(card.result, isNull);
    expect(repository.events, isEmpty);
  });

  test('scores a right second attempt with 0.5', () async {
    final bloc = await start(portion: 1);

    final card = cardOf(await send(bloc, const AnswerChecked('wrong')));
    expect(card.attemptsLeft, 2);
    await send(bloc, const AnswerChecked('word0'));

    expect(repository.events.single.result, ReviewResult.hinted);
  });

  test('fails a sense on the third wrong answer', () async {
    final bloc = await start(portion: 1);

    await send(bloc, const AnswerChecked('wrong'));
    await send(bloc, const AnswerChecked('wrong'));
    expect(repository.events, isEmpty);
    final card = cardOf(await send(bloc, const AnswerChecked('wrong')));

    expect(card.result, ReviewResult.missed);
    expect(repository.events.single.result, ReviewResult.missed);
    final again = cardOf(await send(bloc, const NextCardRequested()));
    expect(again.isSecondLook, isTrue);
    expect(again.attemptsLeft, 3);
  });

  test('shows a failed word once more without changing progress', () async {
    final bloc = await start(portion: 1);

    await send(bloc, const AnswerRevealed());
    final again = cardOf(await send(bloc, const NextCardRequested()));
    expect(again.isSecondLook, isTrue);
    await send(bloc, const AnswerChecked('word0'));

    expect(
      await send(bloc, const NextCardRequested()),
      isA<CardSessionSummary>()
          .having((s) => s.failed.single.wordId, 'failed', 'word-0')
          .having((s) => s.total, 'total', 1),
    );
    expect(repository.events.last.mode, PracticeMode.secondLook);
    expect(repository.progress.values.single.score, 0);
  });

  test('scores a choice', () async {
    final bloc = await start(portion: 1);

    final card = cardOf(await send(bloc, const ChoiceRequested()));
    expect(card.options, contains('word0'));
    await send(bloc, const OptionChosen('word1'));

    expect(repository.events.single.result, ReviewResult.wrongChoice);
  });

  test('offers no choice in a small library', () async {
    final bloc = await start(words: 3, portion: 1);

    expect(cardOf(bloc.state).canChoose, isFalse);
  });

  test('records extra practice apart from the portion', () async {
    final bloc = await start(kind: SessionKind.extra);

    await send(bloc, const AnswerChecked('word0'));

    expect(repository.events.single.mode, PracticeMode.extra);
  });

  test('ends at once when nothing is due', () async {
    final bloc = await start(kind: SessionKind.repeat);

    expect(bloc.state, const CardSessionSummary());
  });
}
