import 'package:material_ui/material_ui.dart';

import 'confirmation_dialog.dart';

Future<bool> showAiSetupDialog(
  BuildContext context, {
  required String savedMessage,
}) => ConfirmationDialog.show(
  context,
  title: 'Set up AI',
  message: 'Lexicon uses your own AI provider to explain words. $savedMessage',
  confirmLabel: 'Open settings',
);
