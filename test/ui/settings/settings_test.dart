import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/data/repositories/settings_repository.dart';
import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/ui/auth/view_models/account_bloc.dart';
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
      modelCatalog: FakeModelCatalog(),
    );
  });

  group('SettingsBloc', () {
    const loaded = SettingsState(nativeLanguage: Language.ru);

    blocTest(
      'loads the stored settings',
      build: () => SettingsBloc(service),
      act: (bloc) => bloc.add(const SettingsOpened()),
      expect: () => [loaded],
    );

    blocTest(
      'stores the selected native language',
      build: () => SettingsBloc(service),
      seed: () => loaded,
      act: (bloc) => bloc.add(const NativeLanguageSelected(Language.en)),
      expect: () => [const SettingsState(nativeLanguage: Language.en)],
      verify: (_) => expect(preferences.values, {'native_lang': 'en'}),
    );
  });

  group('SettingsScreen', () {
    Future<void> openSettings(WidgetTester tester) async {
      await tester.pumpWidget(
        RepositoryProvider.value(
          value: service,
          child: BlocProvider(
            create: (_) =>
                AccountBloc(fakeAuthRepository())..add(const AccountOpened()),
            child: MaterialApp(onGenerateRoute: (_) => SettingsScreen.route()),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('shows languages and leads to the AI model screen', (
      tester,
    ) async {
      await openSettings(tester);
      expect(find.text('Sign in'), findsOneWidget);
      expect(find.text('Native language'), findsOneWidget);
      expect(find.text('Studied language'), findsNothing);
      expect(find.text('Not set'), findsNothing);

      await tester.tap(find.text('AI model'));
      await tester.pumpAndSettle();

      expect(find.text('Google Gemini'), findsOneWidget);
    });
  });
}
