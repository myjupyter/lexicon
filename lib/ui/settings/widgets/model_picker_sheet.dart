import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'package:lexicon/ui/core/adaptive_modal.dart';
import 'package:lexicon/ui/core/empty_state.dart';
import 'package:lexicon/ui/core/search_field.dart';
import 'package:lexicon/ui/settings/view_models/ai_model_bloc.dart';
import 'package:lexicon/ui/settings/widgets/model_id_dialog.dart';

class ModelPickerSheet extends StatefulWidget {
  const ModelPickerSheet({super.key, required this.modelIds});

  final List<String> modelIds;

  static Future<void> show(BuildContext context, List<String> modelIds) async {
    final bloc = context.read<AiModelBloc>();
    final isTyping = await showAdaptiveModal<bool>(
      context,
      showDragHandle: true,
      builder: (_) => BlocProvider.value(
        value: bloc,
        child: ModelPickerSheet(modelIds: modelIds),
      ),
    );
    if (isTyping == true && context.mounted) await ModelIdDialog.show(context);
  }

  @override
  State<ModelPickerSheet> createState() => _ModelPickerSheetState();
}

class _ModelPickerSheetState extends State<ModelPickerSheet> {
  final _query = TextEditingController();

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final chosen = context.read<AiModelBloc>().state.modelId;
    final query = _query.text.trim().toLowerCase();
    final matches = [
      for (final modelId in widget.modelIds)
        if (modelId.toLowerCase().contains(query)) modelId,
    ];
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          child: SearchField(
            controller: _query,
            hint: 'Search models',
            height: 48,
            leading: const Icon(Icons.search),
            // On mobile the keyboard would cover the list right away.
            autofocus: isDesktop,
            onChanged: (_) => setState(() {}),
          ),
        ),
        Flexible(
          child: matches.isEmpty
              ? const EmptyState(fitsContent: true, title: 'No matching models')
              : ListView(
                  shrinkWrap: true,
                  children: [
                    for (final modelId in matches)
                      ListTile(
                        title: Text(modelId),
                        selected: modelId == chosen,
                        trailing: modelId == chosen
                            ? const Icon(Icons.check)
                            : null,
                        onTap: () {
                          context.read<AiModelBloc>().add(
                            ModelSelected(modelId),
                          );
                          Navigator.pop(context);
                        },
                      ),
                  ],
                ),
        ),
        ListTile(
          leading: const Icon(Icons.keyboard_outlined),
          title: const Text('Type a model ID'),
          onTap: () => Navigator.pop(context, true),
        ),
      ],
    );
  }
}
