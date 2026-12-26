import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/data/repositories/settings_repository.dart';
import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/domain/models/language_model.dart';
import 'package:lexicon/ui/settings/view_models/settings_bloc.dart';
import 'package:lexicon/ui/settings/widgets/settings_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../../testing/fakes.dart';

void main() {
  late FakePreferences preferences;
  late FakeKeyStore keyStore;
  late FakeKeyVerifier verifier;
  late SettingsRepository service;

  setUp(() {
    preferences = FakePreferences();
    keyStore = FakeKeyStore();
    verifier = FakeKeyVerifier();
    service = SettingsRepository(
      preferences: preferences,
      keyStore: keyStore,
      keyVerifier: verifier,
    );
  });

  group('SettingsBloc', () {
    const loaded = SettingsState(nativeLanguage: Language.ru);

    blocTest(
      'loads the stored settings',
      setUp: () => keyStore.apiKey = 'secret-1234',
      build: () => SettingsBloc(service),
      act: (bloc) => bloc.add(const SettingsOpened()),
      expect: () => [
        const SettingsState(
          nativeLanguage: Language.ru,
          maskedApiKey: '••••1234',
        ),
      ],
    );

    blocTest(
      'stores the selected native language',
      build: () => SettingsBloc(service),
      seed: () => loaded,
      act: (bloc) => bloc.add(const NativeLanguageSelected(Language.en)),
      expect: () => [const SettingsState(nativeLanguage: Language.en)],
      verify: (_) => expect(preferences.values, {'native_lang': 'en'}),
    );

    blocTest(
      'verifies and saves a key',
      build: () => SettingsBloc(service),
      seed: () => loaded,
      act: (bloc) => bloc.add(const ApiKeySubmitted('secret-1234')),
      expect: () => [
        loaded.withApiKey(null, status: ApiKeyStatus.verifying),
        loaded.withApiKey('••••1234', status: ApiKeyStatus.saved),
      ],
    );

    for (final failure in const <LanguageModelException>[
      InvalidKey(),
      RegionUnsupported(),
      Network(),
    ]) {
      blocTest(
        'does not save a key after ${failure.runtimeType}',
        setUp: () => verifier.failure = failure,
        build: () => SettingsBloc(service),
        seed: () => loaded,
        act: (bloc) => bloc.add(const ApiKeySubmitted('secret-1234')),
        expect: () => [
          loaded.withApiKey(null, status: ApiKeyStatus.verifying),
          loaded.withApiKey(null, error: failure),
        ],
        verify: (_) => expect(keyStore.apiKey, isNull),
      );
    }

    blocTest(
      'removes the key',
      setUp: () => keyStore.apiKey = 'secret-1234',
      build: () => SettingsBloc(service),
      seed: () => loaded.withApiKey('••••1234'),
      act: (bloc) => bloc.add(const ApiKeyRemoved()),
      expect: () => [loaded],
      verify: (_) => expect(keyStore.apiKey, isNull),
    );
  });

  group('SettingsScreen', () {
    Future<void> openSettings(WidgetTester tester) async {
      await tester.pumpWidget(
        RepositoryProvider.value(
          value: service,
          child: MaterialApp(onGenerateRoute: (_) => SettingsScreen.route()),
        ),
      );
      await tester.pumpAndSettle();
    }

    Future<void> submitKey(WidgetTester tester, String apiKey) async {
      await tester.tap(find.text('Not set'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), apiKey);
      await tester.pump();
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
    }

    testWidgets('shows languages, key guidance and the data notice', (
      tester,
    ) async {
      await openSettings(tester);

      expect(find.text('Studied language'), findsOneWidget);
      expect(find.byIcon(Icons.lock_outline), findsOneWidget);
      expect(find.text('How to get a key'), findsOneWidget);
      expect(find.textContaining('free tier'), findsOneWidget);
    });

    testWidgets('an invalid key shows the error and stays unset', (
      tester,
    ) async {
      verifier.failure = const InvalidKey();
      await openSettings(tester);

      await submitKey(tester, 'bad-key');
      expect(
        find.text('This API key is invalid or the balance has no money.'),
        findsOneWidget,
      );

      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(find.text('Not set'), findsOneWidget);
    });

    testWidgets('a valid key is shown masked and can be removed', (
      tester,
    ) async {
      await openSettings(tester);

      await submitKey(tester, 'secret-1234');
      expect(find.text('Verified'), findsOneWidget);

      await tester.tap(find.text('••••1234'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Remove'));
      await tester.pumpAndSettle();
      expect(find.text('Not set'), findsOneWidget);
    });
  });
}
