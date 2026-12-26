import 'package:material_ui/material_ui.dart';

import '../../../domain/models/pipeline.dart';
import '../../core/run_state_text.dart';

class PauseBanner extends StatelessWidget {
  const PauseBanner({
    super.key,
    required this.reason,
    required this.onRetry,
    required this.onOpenSettings,
  });

  final StepError reason;
  final VoidCallback onRetry;
  final VoidCallback onOpenSettings;

  String get _text => reason == StepError.missingKey
      ? 'Add a Gemini API key to finish your words.'
      : 'Words could not be completed. ${stepErrorText(reason)}.';

  @override
  Widget build(BuildContext context) {
    return MaterialBanner(
      leading: const Icon(Icons.pause_circle_outline),
      content: Semantics(liveRegion: true, child: Text(_text)),
      actions: [
        if (isFixedInSettings(reason))
          TextButton(
            onPressed: onOpenSettings,
            child: const Text('Open settings'),
          )
        else
          TextButton(onPressed: onRetry, child: const Text('Retry')),
      ],
    );
  }
}
