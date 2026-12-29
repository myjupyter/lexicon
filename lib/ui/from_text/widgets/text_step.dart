import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/window_field.dart';
import '../../core/window_frame.dart';
import '../view_models/from_text_bloc.dart';

const _clearButtonSpace = 52.0;

class TextStep extends StatelessWidget {
  const TextStep({super.key, required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    const limit = FromTextBloc.maxTextLength;
    return ValueListenableBuilder(
      valueListenable: controller,
      builder: (context, value, _) {
        final length = value.text.trim().runes.length;
        final theme = Theme.of(context);
        return WindowFrame(
          title: 'From text',
          scrollsBody: false,
          body: Padding(
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: [
                Flexible(
                  child: Stack(
                    children: [
                      TextField(
                        controller: controller,
                        autofocus: true,
                        minLines: 5,
                        maxLines: null,
                        keyboardType: TextInputType.multiline,
                        textCapitalization: TextCapitalization.sentences,
                        onChanged: (text) => context.read<FromTextBloc>().add(
                          FromTextEdited(text),
                        ),
                        style: windowFieldStyle(context),
                        decoration: InputDecoration(
                          labelText: 'Text',
                          alignLabelWithHint: true,
                          border: windowFieldBorder,
                          contentPadding: windowFieldPadding.copyWith(
                            right: _clearButtonSpace,
                          ),
                          errorText: length > limit
                              ? 'The text is too long. '
                                    'Use up to $limit characters.'
                              : null,
                          errorMaxLines: 2,
                        ),
                      ),
                      if (value.text.isNotEmpty)
                        Positioned(
                          top: 4,
                          right: 4,
                          child: IconButton(
                            tooltip: 'Clear text',
                            icon: const Icon(Icons.close),
                            onPressed: () {
                              controller.clear();
                              context.read<FromTextBloc>().add(
                                const FromTextCleared(),
                              );
                            },
                          ),
                        ),
                    ],
                  ),
                ),
                Text(
                  '$length / $limit',
                  textAlign: TextAlign.end,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          bottom: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: FilledButton(
              onPressed: FromTextBloc.canConfirm(value.text)
                  ? () => context.read<FromTextBloc>().add(
                      FromTextConfirmed(value.text),
                    )
                  : null,
              child: const Text('Continue'),
            ),
          ),
        );
      },
    );
  }
}
