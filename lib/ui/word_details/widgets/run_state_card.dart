import 'package:material_ui/material_ui.dart';

import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/domain/models/pipeline.dart';
import 'package:lexicon/ui/core/run_state_text.dart';
import 'package:lexicon/ui/core/theme.dart';

class RunStateCard extends StatelessWidget {
  const RunStateCard({
    super.key,
    required this.run,
    required this.language,
    required this.onRetry,
    required this.onAcceptSuggestion,
    required this.onOpenSettings,
  });

  final PipelineRun run;
  final Language language;
  final VoidCallback onRetry;
  final VoidCallback onAcceptSuggestion;
  final VoidCallback onOpenSettings;

  bool get _canRetry =>
      run.status == PipelineStatus.failed ||
      run.status == PipelineStatus.pending && run.error != null;

  bool get _needsUser =>
      run.status == PipelineStatus.failed ||
      run.status == PipelineStatus.needsInput;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final foreground = _needsUser
        ? colors.onErrorContainer
        : colors.onSecondaryContainer;
    final buttonStyle = TextButton.styleFrom(foregroundColor: foreground);
    return Semantics(
      liveRegion: true,
      child: Card.filled(
        margin: EdgeInsets.zero,
        shape: const RoundedRectangleBorder(borderRadius: cardRadius),
        color: _needsUser ? colors.errorContainer : colors.secondaryContainer,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8,
            children: [
              Text(
                runStateText(run, language),
                style: TextStyle(color: foreground),
              ),
              if (run.status == PipelineStatus.running)
                const LinearProgressIndicator(),
              OverflowBar(
                spacing: 8,
                children: [
                  if (run.suggestion case final suggestion?)
                    TextButton(
                      style: buttonStyle,
                      onPressed: onAcceptSuggestion,
                      child: Text('Use “$suggestion”'),
                    ),
                  if (_canRetry)
                    TextButton(
                      style: buttonStyle,
                      onPressed: onRetry,
                      child: const Text('Retry'),
                    ),
                  if (isFixedInSettings(run.error))
                    TextButton(
                      style: buttonStyle,
                      onPressed: onOpenSettings,
                      child: const Text('Open settings'),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
