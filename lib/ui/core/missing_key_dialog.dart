import 'package:material_ui/material_ui.dart';

class MissingKeyDialog extends StatelessWidget {
  const MissingKeyDialog({super.key, required this.savedMessage});

  final String savedMessage;

  static Future<bool> show(
    BuildContext context, {
    required String savedMessage,
  }) async =>
      await showDialog<bool>(
        context: context,
        builder: (_) => MissingKeyDialog(savedMessage: savedMessage),
      ) ??
      false;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add a Gemini API key'),
      content: Text(
        'Lexicon uses your own Gemini API key to explain words. $savedMessage',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Open settings'),
        ),
      ],
    );
  }
}
