import 'package:material_ui/material_ui.dart';

import '../features/words/words_screen.dart';

class LexiconApp extends StatelessWidget {
  const LexiconApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Lexicon',
      theme: _theme(Brightness.light),
      darkTheme: _theme(Brightness.dark),
      home: const WordsScreen(),
    );
  }

  ThemeData _theme(Brightness brightness) => ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: Colors.indigo,
      brightness: brightness,
    ),
  );
}
