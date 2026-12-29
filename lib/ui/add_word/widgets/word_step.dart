import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../domain/models/language.dart';
import '../../../domain/models/language_profile.dart';
import '../../../domain/use_cases/word_queue.dart';
import '../../core/language_flag.dart';
import '../../core/window_field.dart';
import '../../core/window_frame.dart';
import '../view_models/add_word_bloc.dart';

class WordStep extends StatelessWidget {
  const WordStep({
    super.key,
    required this.language,
    required this.controller,
    required this.onFromText,
  });

  final Language language;
  final TextEditingController controller;
  final VoidCallback onFromText;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AddWordBloc>().state;
    void submit() =>
        context.read<AddWordBloc>().add(AddWordSubmitted(controller.text));
    return WindowFrame(
      title: 'Add to ${profileFor(language).endonym}',
      leading: LanguageFlag(language, width: 30),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
        child: TextField(
          controller: controller,
          autofocus: true,
          style: windowFieldStyle(context),
          autocorrect: false,
          textInputAction: TextInputAction.done,
          onChanged: (input) =>
              context.read<AddWordBloc>().add(AddWordInputChanged(input)),
          onEditingComplete: () {},
          onSubmitted: (_) => submit(),
          decoration: InputDecoration(
            labelText: 'Word or expression',
            border: windowFieldBorder,
            contentPadding: windowFieldPadding.copyWith(bottom: 36),
            errorText: _errorText(state),
            errorMaxLines: 2,
          ),
        ),
      ),
      bottom: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 16,
          children: [
            ValueListenableBuilder(
              valueListenable: controller,
              builder: (context, value, _) => FilledButton(
                onPressed: state is AddWordSaving || value.text.trim().isEmpty
                    ? null
                    : submit,
                child: const Text('Analyze'),
              ),
            ),
            TextButton.icon(
              onPressed: state is AddWordSaving ? null : onFromText,
              icon: const Icon(Icons.notes, size: 20),
              label: const Text('From text'),
            ),
          ],
        ),
      ),
    );
  }

  String? _errorText(AddWordState state) => switch (state) {
    AddWordFailed(failure: AddWordFailure.tooLong) =>
      'The input is too long. '
          'Use up to ${WordQueue.maxInputLength} characters.',
    AddWordFailed(failure: AddWordFailure.unexpected) =>
      'Something went wrong.',
    _ => null,
  };
}
