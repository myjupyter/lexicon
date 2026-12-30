import 'package:material_ui/material_ui.dart';

import 'confirmation_dialog.dart';

Future<bool> showMissingKeyDialog(
  BuildContext context, {
  required String savedMessage,
}) => ConfirmationDialog.show(
  context,
  title: 'Add a Gemini API key',
  message:
      'Lexicon uses your own Gemini API key to explain words. $savedMessage',
  confirmLabel: 'Open settings',
);
