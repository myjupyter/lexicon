import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../domain/models/language_profile.dart';
import '../../../domain/models/language.dart';
import '../../../domain/use_cases/word_queue.dart';
import '../../core/language_flag.dart';
import '../view_models/add_word_bloc.dart';

class AddWordSheet extends StatefulWidget {
  const AddWordSheet({
    super.key,
    required this.language,
    required this.onFromText,
  });

  final Language language;
  final VoidCallback onFromText;

  static Future<AddWordCompleted?> show(
    BuildContext context,
    Language language, {
    required VoidCallback onFromText,
  }) => showModalBottomSheet<AddWordCompleted>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) => BlocProvider(
      create: (context) => AddWordBloc(context.read<WordQueue>()),
      child: AddWordSheet(language: language, onFromText: onFromText),
    ),
  );

  @override
  State<AddWordSheet> createState() => _AddWordSheetState();
}

class _AddWordSheetState extends State<AddWordSheet> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() =>
      context.read<AddWordBloc>().add(AddWordSubmitted(_controller.text));

  void _openFromText() {
    Navigator.pop(context);
    widget.onFromText();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AddWordBloc, AddWordState>(
      listenWhen: (_, state) => state is AddWordCompleted,
      listener: (context, state) => Navigator.pop(context, state),
      builder: (context, state) => SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          16,
          24,
          16,
          16 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 16,
          children: [
            Row(
              spacing: 8,
              children: [
                LanguageFlag(widget.language),
                Text(
                  'Add to ${profileFor(widget.language).endonym}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ),
            TextField(
              controller: _controller,
              autofocus: true,
              autocorrect: false,
              textInputAction: TextInputAction.done,
              onChanged: (_) =>
                  context.read<AddWordBloc>().add(const AddWordInputChanged()),
              onEditingComplete: () {},
              onSubmitted: (_) => _submit(),
              decoration: InputDecoration(
                labelText: 'Word or expression',
                border: const OutlineInputBorder(),
                errorText: _errorText(state),
                errorMaxLines: 2,
              ),
            ),
            ValueListenableBuilder(
              valueListenable: _controller,
              builder: (context, value, _) => FilledButton(
                onPressed: state is AddWordSaving || value.text.trim().isEmpty
                    ? null
                    : _submit,
                child: const Text('Analyze'),
              ),
            ),
            TextButton.icon(
              onPressed: state is AddWordSaving ? null : _openFromText,
              icon: const Icon(Icons.notes),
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
