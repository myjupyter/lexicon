import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../domain/use_cases/analyze_word.dart';
import '../../settings/widgets/settings_screen.dart';
import '../view_models/add_word_bloc.dart';
import 'add_word_message.dart';

class AddWordSheet extends StatefulWidget {
  const AddWordSheet({super.key});

  static Future<AddWordCompleted?> show(BuildContext context) =>
      showModalBottomSheet<AddWordCompleted>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        enableDrag: false,
        builder: (context) => BlocProvider(
          create: (context) => AddWordBloc(context.read<AnalyzeWord>()),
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

  void _acceptSuggestion(String suggestion) {
    _controller.text = suggestion;
    _submit();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AddWordBloc, AddWordState>(
      listenWhen: (_, state) => state is AddWordCompleted,
      listener: (context, state) => Navigator.pop(context, state),
      builder: (context, state) {
        final isAnalyzing = state is AddWordAnalyzing;
        return PopScope(
          canPop: !isAnalyzing,
          child: SingleChildScrollView(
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
                  readOnly: isAnalyzing,
                  autocorrect: false,
                  textInputAction: TextInputAction.done,
                  onChanged: (_) => context.read<AddWordBloc>().add(
                    const AddWordInputChanged(),
                  ),
                  onEditingComplete: () {},
                  onSubmitted: (_) => _submit(),
                  decoration: const InputDecoration(
                    labelText: 'Word or expression',
                    border: OutlineInputBorder(),
                  ),
                ),
                if (isAnalyzing) const LinearProgressIndicator(),
                AddWordMessage(
                  state: state,
                  onAcceptSuggestion: _acceptSuggestion,
                  onRetry: _submit,
                  onOpenSettings: () =>
                      Navigator.push(context, SettingsScreen.route()),
                ),
                ValueListenableBuilder(
                  valueListenable: _controller,
                  builder: (context, value, _) => FilledButton(
                    onPressed: isAnalyzing || value.text.trim().isEmpty
                        ? null
                        : _submit,
                    child: Text(isAnalyzing ? 'Analyzing…' : 'Analyze'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
