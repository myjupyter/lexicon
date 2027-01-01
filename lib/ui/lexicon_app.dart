import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'package:lexicon/data/repositories/auth_repository.dart';
import 'package:lexicon/data/repositories/category_repository.dart';
import 'package:lexicon/data/repositories/context_repository.dart';
import 'package:lexicon/data/repositories/draft_repository.dart';
import 'package:lexicon/data/repositories/language_repository.dart';
import 'package:lexicon/data/repositories/settings_repository.dart';
import 'package:lexicon/data/repositories/word_repository.dart';
import 'package:lexicon/domain/models/emoji_catalog.dart';
import 'package:lexicon/domain/models/theme_preference.dart';
import 'package:lexicon/domain/use_cases/practice/reminders.dart';
import 'package:lexicon/domain/use_cases/context/text_translator.dart';
import 'package:lexicon/domain/use_cases/practice/practice.dart';
import 'package:lexicon/domain/use_cases/practice/gaps/gap_preparation.dart';
import 'package:lexicon/domain/use_cases/practice/review/reviews.dart';
import 'package:lexicon/domain/use_cases/word_queue.dart';
import 'package:lexicon/ui/app/view_models/app_bloc.dart';
import 'package:lexicon/ui/app/view_models/learning_goals_bloc.dart';
import 'package:lexicon/ui/app/view_models/theme_bloc.dart';
import 'package:lexicon/ui/auth/view_models/account_bloc.dart';
import 'package:lexicon/ui/core/theme.dart';
import 'package:lexicon/ui/languages/view_models/languages_bloc.dart';
import 'package:lexicon/ui/languages/widgets/language_selection_screen.dart';
import 'package:lexicon/ui/practice/widgets/practice_screen.dart';
import 'package:lexicon/ui/words/view_models/words_bloc.dart';
import 'package:lexicon/ui/words/widgets/words_screen.dart';

class LexiconApp extends StatefulWidget {
  const LexiconApp({
    super.key,
    required this.settingsRepository,
    required this.languageRepository,
    required this.wordRepository,
    required this.categoryRepository,
    required this.emojiCatalog,
    required this.wordQueue,
    required this.textTranslator,
    required this.contextRepository,
    required this.draftRepository,
    required this.practice,
    required this.reviews,
    required this.reminders,
    required this.gapPreparation,
    required this.authRepository,
  });

  final SettingsRepository settingsRepository;
  final LanguageRepository languageRepository;
  final WordRepository wordRepository;
  final CategoryRepository categoryRepository;
  final EmojiCatalog emojiCatalog;
  final WordQueue wordQueue;
  final TextTranslator textTranslator;
  final ContextRepository contextRepository;
  final DraftRepository draftRepository;
  final Practice practice;
  final Reviews reviews;
  final Reminders reminders;
  final GapPreparation gapPreparation;
  final AuthRepository authRepository;

  @override
  State<LexiconApp> createState() => _LexiconAppState();
}

class _LexiconAppState extends State<LexiconApp> {
  late final AppLifecycleListener _lifecycle;
  late final AppBloc _app;
  final _navigator = GlobalKey<NavigatorState>();

  @override
  void initState() {
    super.initState();
    _app = AppBloc(
      languages: widget.languageRepository,
      queue: widget.wordQueue,
      reminders: widget.reminders,
    );
    _lifecycle = AppLifecycleListener(
      onResume: () => _app.add(const AppResumed()),
    );
  }

  void _openPractice(BuildContext context, AppState state) {
    final request = state.practice;
    if (request == null) return;
    _navigator.currentState
      ?..popUntil((route) => route.isFirst)
      ..push(PracticeScreen.route(request.language));
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    unawaited(_app.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider.value(value: widget.settingsRepository),
        RepositoryProvider.value(value: widget.wordRepository),
        RepositoryProvider.value(value: widget.categoryRepository),
        RepositoryProvider.value(value: widget.emojiCatalog),
        RepositoryProvider.value(value: widget.wordQueue),
        RepositoryProvider.value(value: widget.textTranslator),
        RepositoryProvider.value(value: widget.contextRepository),
        RepositoryProvider.value(value: widget.draftRepository),
        RepositoryProvider.value(value: widget.practice),
        RepositoryProvider.value(value: widget.reviews),
        RepositoryProvider.value(value: widget.reminders),
        RepositoryProvider.value(value: widget.gapPreparation),
        RepositoryProvider.value(value: widget.languageRepository),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (_) =>
                ThemeBloc(widget.settingsRepository)
                  ..add(const ThemeRequested()),
          ),
          BlocProvider(
            create: (_) =>
                LearningGoalsBloc(widget.practice)
                  ..add(const LearningGoalsRequested()),
          ),
          BlocProvider(
            create: (_) =>
                LanguagesBloc(widget.languageRepository)
                  ..add(const LanguagesRequested()),
          ),
          // Above the screens, so a sign-in outlives the screen that began it.
          BlocProvider(
            create: (_) =>
                AccountBloc(widget.authRepository)..add(const AccountOpened()),
          ),
        ],
        child: BlocListener<AppBloc, AppState>(
          bloc: _app,
          listener: _openPractice,
          child: BlocBuilder<ThemeBloc, ThemePreference>(
            builder: (context, preference) => MaterialApp(
              navigatorKey: _navigator,
              title: 'Lexicon',
              theme: appTheme(Brightness.light),
              darkTheme: appTheme(Brightness.dark),
              themeMode: switch (preference) {
                ThemePreference.system => ThemeMode.system,
                ThemePreference.light => ThemeMode.light,
                ThemePreference.dark => ThemeMode.dark,
              },
              home: const _Home(),
            ),
          ),
        ),
      ),
    );
  }
}

class _Home extends StatelessWidget {
  const _Home();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LanguagesBloc, LanguagesState>(
      builder: (context, state) {
        final selection = state.selection;
        if (selection == null) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        final active = selection.active;
        if (active == null) return const LanguageSelectionScreen();
        return BlocProvider(
          key: ValueKey(active),
          create: (context) => WordsBloc(
            language: active,
            words: context.read<WordRepository>(),
            categories: context.read<CategoryRepository>(),
            queue: context.read<WordQueue>(),
          )..add(const WordsRequested()),
          child: const WordsScreen(),
        );
      },
    );
  }
}
