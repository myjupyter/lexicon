import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'package:lexicon/ui/settings/view_models/ai_model_bloc.dart';

class ModelIdDialog extends StatefulWidget {
  const ModelIdDialog({super.key});

  static Future<void> show(BuildContext context) {
    final bloc = context.read<AiModelBloc>();
    return showDialog<void>(
      context: context,
      builder: (_) =>
          BlocProvider.value(value: bloc, child: const ModelIdDialog()),
    );
  }

  @override
  State<ModelIdDialog> createState() => _ModelIdDialogState();
}

class _ModelIdDialogState extends State<ModelIdDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    final modelId = _controller.text.trim();
    if (modelId.isEmpty) return;
    context.read<AiModelBloc>().add(ModelSelected(modelId));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Model ID'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        autocorrect: false,
        enableSuggestions: false,
        onSubmitted: (_) => _save(),
        decoration: const InputDecoration(labelText: 'Model ID'),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ValueListenableBuilder(
          valueListenable: _controller,
          builder: (context, value, _) => FilledButton(
            onPressed: value.text.trim().isEmpty ? null : _save,
            child: const Text('Use'),
          ),
        ),
      ],
    );
  }
}
