import 'package:material_ui/material_ui.dart';

class WordsScreen extends StatelessWidget {
  const WordsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Lexicon')),
      body: const Center(child: Text('No words yet')),
    );
  }
}
