import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon/data/repositories/settings_repository.dart';
import 'package:lexicon/domain/models/ai_provider.dart';
import 'package:lexicon/domain/models/language_model.dart';
import 'package:lexicon/ui/core/empty_state.dart';
import 'package:lexicon/ui/core/search_field.dart';
import 'package:lexicon/ui/settings/view_models/ai_model_bloc.dart';
import 'package:lexicon/ui/settings/widgets/ai_model_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../../testing/fakes.dart';

final defaultModel = geminiProvider.defaultModelId!;

void main() {
  late FakePreferences preferences;
  late FakeKeyStore keyStore;
  late FakeKeyVerifier verifier;
  late FakeModelCatalog catalog;
  late SettingsRepository service;

  setUp(() {
    preferences = FakePreferences();
    keyStore = FakeKeyStore('secret-1234');
    verifier = FakeKeyVerifier();
    catalog = FakeModelCatalog();
    service = fakeSettings(
      preferences: preferences,
      keyStore: keyStore,
      verifier: verifier,
      catalog: catalog,
    );
  });

  group('AiModelBloc', () {
    final withoutKey = AiModelState(
      provider: geminiProvider,
      modelId: defaultModel,
    );
    final withKey = AiModelState(
      provider: geminiProvider,
      modelId: defaultModel,
      maskedApiKey: '••••1234',
    );
    final listed = ModelListLoaded([defaultModel, 'gemini-next']);

    blocTest(
      'loads the key, the model and the model list',
      build: () => AiModelBloc(service),
      act: (bloc) => bloc.add(const AiModelOpened()),
      expect: () => [
        withKey,
        withKey.copyWith(models: const ModelListLoading()),
        withKey.copyWith(models: listed),
      ],
      verify: (_) => expect(catalog.checkedModelIds, isEmpty),
    );

    blocTest(
      'does not load models without a key',
      setUp: () => keyStore.apiKey = null,
      build: () => AiModelBloc(service),
      act: (bloc) => bloc.add(const AiModelOpened()),
      expect: () => [withoutKey],
    );

    blocTest(
      'keeps the model when the list cannot be loaded',
      setUp: () => catalog.listFailure = const Network(),
      build: () => AiModelBloc(service),
      seed: () => withKey,
      act: (bloc) => bloc.add(const ModelListRequested()),
      expect: () => [
        withKey.copyWith(models: const ModelListLoading()),
        withKey.copyWith(models: const ModelListFailed(Network())),
      ],
    );

    blocTest(
      'verifies and saves a key without checking it',
      setUp: () => keyStore.apiKey = null,
      build: () => AiModelBloc(service),
      seed: () => withoutKey,
      act: (bloc) => bloc.add(const ApiKeySubmitted('secret-1234')),
      expect: () => [
        withoutKey.withApiKey(null, status: ApiKeyStatus.verifying),
        withoutKey.withApiKey('••••1234', status: ApiKeyStatus.saved),
        withoutKey
            .withApiKey('••••1234', status: ApiKeyStatus.saved)
            .copyWith(models: const ModelListLoading()),
        withoutKey
            .withApiKey('••••1234', status: ApiKeyStatus.saved)
            .copyWith(models: listed),
      ],
      verify: (_) => expect(catalog.checkedModelIds, isEmpty),
    );

    for (final failure in const <LanguageModelException>[
      InvalidKey(),
      RegionUnsupported(),
      Network(),
    ]) {
      blocTest(
        'does not save a key after ${failure.runtimeType}',
        setUp: () {
          keyStore.apiKey = null;
          verifier.failure = failure;
        },
        build: () => AiModelBloc(service),
        seed: () => withoutKey,
        act: (bloc) => bloc.add(const ApiKeySubmitted('secret-1234')),
        expect: () => [
          withoutKey.withApiKey(null, status: ApiKeyStatus.verifying),
          withoutKey.withApiKey(null, error: failure),
        ],
        verify: (_) => expect(keyStore.apiKey, isNull),
      );
    }

    blocTest(
      'removing the key clears the list and the check result',
      build: () => AiModelBloc(service),
      seed: () =>
          withKey.copyWith(models: listed, check: const CheckSucceeded()),
      act: (bloc) => bloc.add(const ApiKeyRemoved()),
      expect: () => [withoutKey],
      verify: (_) => expect(keyStore.apiKey, isNull),
    );

    blocTest(
      'choosing a model stores it and drops the old check result',
      build: () => AiModelBloc(service),
      seed: () => withKey.copyWith(check: const CheckSucceeded()),
      act: (bloc) => bloc.add(const ModelSelected('gemini-next')),
      expect: () => [withKey.copyWith(modelId: 'gemini-next')],
      verify: (_) async => expect(await service.modelId(), 'gemini-next'),
    );

    blocTest(
      'switching the provider loads its settings without old results',
      build: () => AiModelBloc(service),
      seed: () =>
          withKey.copyWith(models: listed, check: const CheckSucceeded()),
      act: (bloc) => bloc.add(const ProviderSelected(openAiProvider)),
      expect: () => [const AiModelState(provider: openAiProvider)],
    );

    blocTest(
      'discards a check result that arrives after switching',
      setUp: () => catalog.checkGate = Completer<void>(),
      build: () => AiModelBloc(service),
      seed: () => withKey,
      act: (bloc) async {
        bloc.add(const ConnectionCheckRequested());
        await pumpEventQueue();
        bloc.add(const ProviderSelected(openAiProvider));
        await pumpEventQueue();
        catalog.checkGate!.complete();
      },
      expect: () => [
        withKey.copyWith(check: const CheckRunning()),
        const AiModelState(provider: openAiProvider),
      ],
    );

    test('marks a chosen model that is no longer listed', () {
      expect(
        withKey
            .copyWith(models: const ModelListLoaded(['gemini-next']))
            .isModelUnlisted,
        isTrue,
      );
      expect(withKey.copyWith(models: listed).isModelUnlisted, isFalse);
    });

    blocTest(
      'checks the chosen model',
      build: () => AiModelBloc(service),
      seed: () => withKey,
      act: (bloc) => bloc.add(const ConnectionCheckRequested()),
      expect: () => [
        withKey.copyWith(check: const CheckRunning()),
        withKey.copyWith(check: const CheckSucceeded()),
      ],
      verify: (_) => expect(catalog.checkedModelIds, [defaultModel]),
    );

    blocTest(
      'reports why a check failed',
      setUp: () => catalog.checkFailure = const RateLimited(),
      build: () => AiModelBloc(service),
      seed: () => withKey,
      act: (bloc) => bloc.add(const ConnectionCheckRequested()),
      expect: () => [
        withKey.copyWith(check: const CheckRunning()),
        withKey.copyWith(check: const CheckFailed(RateLimited())),
      ],
    );

    blocTest(
      'ignores a result for a model that is no longer chosen',
      setUp: () => catalog.checkGate = Completer<void>(),
      build: () => AiModelBloc(service),
      seed: () => withKey,
      act: (bloc) async {
        bloc.add(const ConnectionCheckRequested());
        await pumpEventQueue();
        bloc.add(const ModelSelected('gemini-next'));
        await pumpEventQueue();
        catalog.checkGate!.complete();
      },
      expect: () => [
        withKey.copyWith(check: const CheckRunning()),
        withKey.copyWith(modelId: 'gemini-next'),
      ],
    );
  });

  group('AiModelScreen', () {
    Future<void> openScreen(WidgetTester tester) async {
      await tester.pumpWidget(
        RepositoryProvider.value(
          value: service,
          child: MaterialApp(onGenerateRoute: (_) => AiModelScreen.route()),
        ),
      );
      await tester.pumpAndSettle();
    }

    Future<void> tapText(WidgetTester tester, String text) async {
      await tester.ensureVisible(find.text(text));
      await tester.pumpAndSettle();
      await tester.tap(find.text(text));
      await tester.pumpAndSettle();
    }

    Future<void> submitKey(WidgetTester tester, String apiKey) async {
      await tapText(tester, 'Not set');
      await tester.enterText(find.byType(TextField), apiKey);
      await tester.pump();
      await tapText(tester, 'Save');
    }

    bool canCheck(WidgetTester tester) =>
        tester.widget<FilledButton>(find.byType(FilledButton)).enabled;

    testWidgets('shows the provider, key guidance and the data notice', (
      tester,
    ) async {
      await openScreen(tester);

      expect(find.text('Google Gemini'), findsOneWidget);
      expect(find.text('How to get a key'), findsOneWidget);
      expect(find.textContaining('free tier'), findsOneWidget);
      expect(find.text(defaultModel), findsOneWidget);
    });

    testWidgets('without a key the list and the check are unavailable', (
      tester,
    ) async {
      keyStore.apiKey = null;
      await openScreen(tester);

      await tapText(tester, defaultModel);
      expect(find.text('gemini-next'), findsNothing);
      await tapText(tester, 'Cancel');
      await tester.ensureVisible(find.text('Check'));
      expect(canCheck(tester), isFalse);
    });

    testWidgets('an invalid key shows the error and stays unset', (
      tester,
    ) async {
      keyStore.apiKey = null;
      verifier.failure = const InvalidKey();
      await openScreen(tester);

      await submitKey(tester, 'bad-key');
      expect(
        find.text('This API key is invalid or the balance has no money.'),
        findsOneWidget,
      );

      await tapText(tester, 'Cancel');
      expect(find.text('Not set'), findsOneWidget);
    });

    testWidgets('a valid key is shown masked and can be removed', (
      tester,
    ) async {
      keyStore.apiKey = null;
      await openScreen(tester);

      await submitKey(tester, 'secret-1234');
      expect(find.text('Verified'), findsOneWidget);

      await tapText(tester, '••••1234');
      await tapText(tester, 'Remove');
      expect(find.text('Not set'), findsOneWidget);
    });

    testWidgets('a model can be chosen from the list', (tester) async {
      await openScreen(tester);

      await tapText(tester, defaultModel);
      await tapText(tester, 'gemini-next');

      expect(find.text('gemini-next'), findsOneWidget);
      expect(find.text(defaultModel), findsNothing);
      expect(preferences.values['model_id'], 'gemini-next');
    });

    testWidgets('the models can be searched in a dialog on desktop', (
      tester,
    ) async {
      catalog.modelIds = [defaultModel, 'gemini-next'];
      await openScreen(tester);
      await tapText(tester, defaultModel);
      expect(find.byType(Dialog), findsOneWidget);
      expect(find.byType(SearchField), findsOneWidget);

      await tester.enterText(find.byType(TextField), ' NEXT');
      await tester.pump();
      expect(find.widgetWithText(ListTile, 'gemini-next'), findsOneWidget);
      expect(find.byIcon(Icons.check), findsNothing);

      await tester.enterText(find.byType(TextField), 'absent');
      await tester.pump();
      expect(
        find.widgetWithText(EmptyState, 'No matching models'),
        findsOneWidget,
      );
    }, variant: TargetPlatformVariant.desktop());

    testWidgets('marks a chosen model that is not listed', (tester) async {
      catalog.modelIds = ['gemini-next'];
      await openScreen(tester);

      expect(find.text('Not available from this provider'), findsOneWidget);
    });

    testWidgets('a failed model list can be loaded again', (tester) async {
      catalog.listFailure = const Network();
      await openScreen(tester);
      expect(find.text('Needs an internet connection'), findsOneWidget);

      catalog.listFailure = null;
      await tapText(tester, 'Try again');

      expect(find.text('Needs an internet connection'), findsNothing);
    });

    testWidgets('another provider asks for its key and then a model', (
      tester,
    ) async {
      catalog.modelIds = ['gpt-next'];
      await openScreen(tester);

      await tapText(tester, 'Google Gemini');
      await tapText(tester, 'OpenAI');
      expect(find.text('Not set'), findsOneWidget);
      expect(find.text('Choose a model'), findsOneWidget);
      expect(find.textContaining('sent to OpenAI'), findsOneWidget);

      await submitKey(tester, 'openai-key2');
      expect(find.text('A model is needed to use AI'), findsOneWidget);
      await tester.ensureVisible(find.text('Check'));
      expect(canCheck(tester), isFalse);

      await tapText(tester, 'Choose a model');
      await tapText(tester, 'gpt-next');
      expect(canCheck(tester), isTrue);
    });

    testWidgets('without a model list the model is typed', (tester) async {
      await service.setProvider(glmProvider);
      await openScreen(tester);

      await tapText(tester, 'Choose a model');
      await tester.enterText(find.byType(TextField), 'glm-next');
      await tester.pump();
      await tapText(tester, 'Use');

      expect(find.text('glm-next'), findsOneWidget);
    });

    testWidgets('a model ID can be typed when the list fails', (tester) async {
      catalog.listFailure = const Network();
      await openScreen(tester);

      await tapText(tester, defaultModel);
      await tester.enterText(find.byType(TextField), ' my-model ');
      await tester.pump();
      await tapText(tester, 'Use');

      expect(find.text('my-model'), findsOneWidget);
      expect(await service.modelId(), 'my-model');
    });

    testWidgets('a model ID can be typed from the model list', (tester) async {
      await openScreen(tester);
      expect(find.text('Type a model ID'), findsNothing);

      await tapText(tester, defaultModel);
      await tapText(tester, 'Type a model ID');
      await tester.enterText(find.byType(TextField), 'my-model');
      await tester.pump();
      await tapText(tester, 'Use');

      expect(await service.modelId(), 'my-model');
    });

    testWidgets('a custom server needs its address first', (tester) async {
      await service.setProvider(customProvider);
      catalog.modelIds = ['llama3'];
      await openScreen(tester);
      expect(find.text('No server address'), findsOneWidget);
      expect(find.text('How to get a key'), findsNothing);
      expect(find.textContaining('your server'), findsOneWidget);
      await tester.ensureVisible(find.text('Check'));
      expect(canCheck(tester), isFalse);
      expect(find.text('Add the server address first'), findsOneWidget);
      await tapText(tester, 'Choose a model');
      expect(find.byType(TextField), findsNothing);

      await tapText(tester, 'No server address');
      await tester.enterText(
        find.byType(TextField),
        'http://192.168.1.20:11434/v1',
      );
      await tester.pump();
      await tapText(tester, 'Save');

      expect(find.text('http://192.168.1.20:11434/v1'), findsOneWidget);
      expect(find.text('The key is optional'), findsOneWidget);
      await submitKey(tester, 'server-key1');
      expect(find.text('Saved'), findsOneWidget);
      await tapText(tester, 'Choose a model');
      await tapText(tester, 'llama3');
      expect(canCheck(tester), isTrue);
    });

    for (final (name, address, failure, message) in [
      (
        'a public http address',
        'http://ai.example.com',
        null,
        'Use https. Plain http works only on this device or your local network.',
      ),
      (
        'text that is not an address',
        'server',
        null,
        'Enter an address that starts with http:// or https://.',
      ),
      (
        'a server with another API',
        'http://localhost:1234/api/v1',
        const EmptyResponse(),
        'This is not an OpenAI-compatible API. The address usually ends in /v1.',
      ),
      (
        'a server that does not answer',
        'http://localhost:1/v1',
        const Network(),
        'The server cannot be reached.',
      ),
    ]) {
      testWidgets('tells why $name is not saved', (tester) async {
        await service.setProvider(customProvider);
        catalog.listFailure = failure;
        await openScreen(tester);

        await tapText(tester, 'No server address');
        await tester.enterText(find.byType(TextField), address);
        await tester.pump();
        await tapText(tester, 'Save');

        expect(find.text(message), findsOneWidget);
        expect(await service.serverAddress(), isNull);
      });
    }

    testWidgets('the check shows its result', (tester) async {
      await openScreen(tester);

      await tapText(tester, 'Check');
      await tester.ensureVisible(find.text('The connection works'));

      catalog.checkFailure = const ModelUnavailable();
      await tapText(tester, 'Check');
      expect(find.text('The chosen model is unavailable'), findsOneWidget);
    });
  });
}
