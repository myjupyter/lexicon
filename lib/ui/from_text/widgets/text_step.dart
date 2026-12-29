import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/window_frame.dart';
import '../view_models/from_text_bloc.dart';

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
        return WindowFrame(
          title: 'From text',
          scrollsBody: false,
          body: Padding(
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
            child: TextField(
              controller: controller,
              autofocus: true,
              minLines: 6,
              maxLines: null,
              keyboardType: TextInputType.multiline,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: 'Text',
                alignLabelWithHint: true,
                border: const OutlineInputBorder(),
                counterText: '$length / $limit',
                errorText: length > limit
                    ? 'The text is too long. Use up to $limit characters.'
                    : null,
                errorMaxLines: 2,
              ),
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
