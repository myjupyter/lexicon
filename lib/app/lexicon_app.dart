import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../features/words/words_bloc.dart';
import '../features/words/words_screen.dart';
import '../services/settings_service.dart';
import '../services/word_service.dart';

class LexiconApp extends StatelessWidget {
  const LexiconApp({
    super.key,
    required this.settingsService,
    required this.wordService,
  });

  final SettingsService settingsService;
  final WordService wordService;

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider.value(value: settingsService),
        RepositoryProvider.value(value: wordService),
      ],
      child: MaterialApp(
        title: 'Lexicon',
        theme: _theme(Brightness.light),
        darkTheme: _theme(Brightness.dark),
        home: BlocProvider(
          create: (_) =>
              WordsBloc(words: wordService, settings: settingsService)
                ..add(const WordsRequested()),
          child: const WordsScreen(),
        ),
      ),
    );
  }

  ThemeData _theme(Brightness brightness) => ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: Colors.indigo,
      brightness: brightness,
    ),
  );
}
