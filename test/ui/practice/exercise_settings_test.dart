import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/domain/models/practice.dart';
import 'package:lexicon/domain/use_cases/practice/practice.dart';
import 'package:lexicon/ui/practice/view_models/exercise_settings_bloc.dart';
import 'package:lexicon/ui/practice/widgets/exercise_settings_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../../testing/fakes.dart';

void main() {
  late FakePracticeRepository repository;

  setUp(() => repository = FakePracticeRepository());

  ExerciseSettingsBloc bloc(Language language) => ExerciseSettingsBloc(
    practice: fakePractice(repository),
    exercise: ExerciseType.cards,
    language: language,
  );

  Future<PracticeSettings> saved(Language language) =>
      repository.settings(ExerciseType.cards, language);

  blocTest(
    'saves a portion size for one language only',
    build: () => bloc(Language.fr),
    act: (bloc) async {
      bloc.add(const ExerciseSettingsRequested());
      await Future<void>.delayed(Duration.zero);
      bloc.add(const BatchSizeSelected(20));
    },
    verify: (_) async {
      final french = await saved(Language.fr);
      expect(french.batchSize, 20);
      expect((await saved(Language.en)).batchSize, 10);
    },
  );

  Future<void> open(WidgetTester tester, Language language) async {
    await tester.pumpWidget(
      MultiRepositoryProvider(
        providers: [
          RepositoryProvider<Practice>.value(value: fakePractice(repository)),
        ],
        child: MaterialApp(
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => Navigator.push(
                context,
                ExerciseSettingsScreen.route(
                  context,
                  ExerciseType.cards,
                  language,
                ),
              ),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
  }

  testWidgets('keeps the chosen values per language', (tester) async {
    await open(tester, Language.fr);
    expect(find.text('After 30 days'), findsNothing);

    await tester.tap(find.text('20'));
    await tester.tap(find.text('Check learned words'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('After 60 days'));
    await tester.pumpAndSettle();

    final french = await saved(Language.fr);
    expect(french.batchSize, 20);
    expect(french.checkLearnedDays, 60);
    expect((await saved(Language.en)).checkLearnedDays, isNull);
  });

  testWidgets('shows only the size and the control check', (tester) async {
    await open(tester, Language.en);

    expect(find.text('Words per portion'), findsOneWidget);
    expect(find.text('Check learned words'), findsOneWidget);
    expect(find.text('Practice days'), findsNothing);
    expect(find.text('Mon'), findsNothing);
    expect(find.text('Reminder'), findsNothing);
  });
}
