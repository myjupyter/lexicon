import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../data/repositories/settings_repository.dart';
import '../data/repositories/word_repository.dart';
import '../domain/use_cases/word_queue.dart';
import 'core/theme.dart';
import 'words/view_models/words_bloc.dart';
import 'words/widgets/words_screen.dart';

class LexiconApp extends StatelessWidget {
  const LexiconApp({
    super.key,
    required this.settingsRepository,
    required this.wordRepository,
    required this.wordQueue,
  });

  final SettingsRepository settingsRepository;
  final WordRepository wordRepository;
  final WordQueue wordQueue;

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider.value(value: settingsRepository),
        RepositoryProvider.value(value: wordRepository),
        RepositoryProvider.value(value: wordQueue),
      ],
      child: MaterialApp(
        title: 'Lexicon',
        theme: appTheme(Brightness.light),
        darkTheme: appTheme(Brightness.dark),
        home: BlocProvider(
          create: (_) =>
              WordsBloc(words: wordRepository)..add(const WordsRequested()),
          child: const WordsScreen(),
        ),
      ),
    );
  }
}
