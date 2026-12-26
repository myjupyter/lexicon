import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../domain/use_cases/word_queue.dart';
import '../view_models/add_word_bloc.dart';

class AddWordSheet extends StatefulWidget {
  const AddWordSheet({super.key});

  static Future<AddWordCompleted?> show(BuildContext context) =>
      showModalBottomSheet<AddWordCompleted>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        builder: (context) => BlocProvider(
          create: (context) => AddWordBloc(context.read<WordQueue>()),
          child: const AddWordSheet(),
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
