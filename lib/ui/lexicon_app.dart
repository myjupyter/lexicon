import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../data/repositories/category_repository.dart';
import '../data/repositories/settings_repository.dart';
import '../data/repositories/word_repository.dart';
import '../domain/models/language.dart';
import '../domain/use_cases/word_queue.dart';
import 'core/theme.dart';
import 'words/view_models/words_bloc.dart';
import 'words/widgets/words_screen.dart';

class LexiconApp extends StatefulWidget {
  const LexiconApp({
    super.key,
    required this.settingsRepository,
    required this.wordRepository,
    required this.categoryRepository,
    required this.wordQueue,
  });

  final SettingsRepository settingsRepository;
  final WordRepository wordRepository;
  final CategoryRepository categoryRepository;
  final WordQueue wordQueue;

  @override
  State<LexiconApp> createState() => _LexiconAppState();
}

class _LexiconAppState extends State<LexiconApp> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: () => unawaited(widget.wordQueue.wake()),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider.value(value: widget.settingsRepository),
        RepositoryProvider.value(value: widget.wordRepository),
        RepositoryProvider.value(value: widget.categoryRepository),
        RepositoryProvider.value(value: widget.wordQueue),
      ],
      child: MaterialApp(
        title: 'Lexicon',
        theme: appTheme(Brightness.light),
        darkTheme: appTheme(Brightness.dark),
        home: BlocProvider(
          create: (_) => WordsBloc(
            language: Language.en,
            words: widget.wordRepository,
            categories: widget.categoryRepository,
            queue: widget.wordQueue,
          )..add(const WordsRequested()),
          child: const WordsScreen(),
        ),
      ),
    );
  }
}
