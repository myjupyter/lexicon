import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/domain/models/ai_provider.dart';
import 'package:lexicon/ui/settings/widgets/provider_logo.dart';
import 'package:lexicon/data/repositories/settings_repository.dart';
import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/domain/models/theme_preference.dart';
import 'package:lexicon/ui/app/view_models/theme_bloc.dart';
import 'package:lexicon/ui/auth/view_models/account_bloc.dart';
import 'package:lexicon/ui/core/theme.dart';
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
    service = fakeSettings(
      preferences: preferences,
      keyStore: keyStore,
      verifier: verifier,
      catalog: FakeModelCatalog(),
    );
  });

  group('SettingsBloc', () {
    const loaded = SettingsState(
      nativeLanguage: Language.ru,
      provider: geminiProvider,
    );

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
      expect: () => [
        const SettingsState(
          nativeLanguage: Language.en,
          provider: geminiProvider,
        ),
      ],
      verify: (_) => expect(preferences.values, {'native_lang': 'en'}),
    );
  });

  group('ThemeBloc', () {
    blocTest(
      'loads the stored theme',
      setUp: () => preferences.values['theme'] = 'dark',
      build: () => ThemeBloc(service),
      act: (bloc) => bloc.add(const ThemeRequested()),
      expect: () => [ThemePreference.dark],
    );

    blocTest(
      'stores the selected theme',
      build: () => ThemeBloc(service),
      act: (bloc) => bloc.add(const ThemeSelected(ThemePreference.light)),
      expect: () => [ThemePreference.light],
      verify: (_) => expect(preferences.values, {'theme': 'light'}),
    );
  });

  group('SettingsScreen', () {
    Future<void> openSettings(WidgetTester tester) async {
      await tester.pumpWidget(
        RepositoryProvider.value(
          value: service,
          child: MultiBlocProvider(
            providers: [
              BlocProvider(
                create: (_) =>
                    AccountBloc(fakeAuthRepository())
                      ..add(const AccountOpened()),
              ),
              BlocProvider(create: (_) => ThemeBloc(service)),
            ],
            child: MaterialApp(
              theme: appTheme(Brightness.light),
              onGenerateRoute: (_) => SettingsScreen.route(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('shows the logo of the chosen provider', (tester) async {
      await openSettings(tester);

      await service.setProvider(openAiProvider);
      await tester.pumpAndSettle();

      expect(find.text('OpenAI'), findsOneWidget);
      final logo = tester.widget<Image>(find.byType(Image));
      expect(logo.image, AssetImage(ProviderLogo.assetOf(openAiProvider)));
    });

    testWidgets('shows languages and leads to the AI model screen', (
      tester,
    ) async {
      await openSettings(tester);
      expect(find.text('Sign in'), findsOneWidget);
      expect(find.text('Native language'), findsOneWidget);
      expect(find.text('Studied language'), findsNothing);
      expect(find.text('Not set'), findsNothing);

      expect(find.text('Google Gemini'), findsOneWidget);

      await tester.tap(find.text('AI model'));
      await tester.pumpAndSettle();

      expect(find.text('Google Gemini'), findsOneWidget);
      expect(find.byIcon(Icons.arrow_back_ios_new), findsOneWidget);
    });

    testWidgets('switches the theme', (tester) async {
      await openSettings(tester);

      await tester.tap(find.text('Dark'));
      await tester.pumpAndSettle();

      expect(preferences.values['theme'], 'dark');
    });
  });
}
