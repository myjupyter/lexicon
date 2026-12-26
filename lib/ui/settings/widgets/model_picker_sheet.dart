import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/adaptive_modal.dart';
import '../view_models/ai_model_bloc.dart';

class ModelPickerSheet extends StatefulWidget {
  const ModelPickerSheet({super.key, required this.modelIds});

  final List<String> modelIds;

  static Future<void> show(BuildContext context, List<String> modelIds) {
    final bloc = context.read<AiModelBloc>();
    return showAdaptiveModal<void>(
      context,
      showDragHandle: true,
      builder: (_) => BlocProvider.value(
        value: bloc,
        child: ModelPickerSheet(modelIds: modelIds),
      ),
    );
  }

  @override
  State<ModelPickerSheet> createState() => _ModelPickerSheetState();
}

class _ModelPickerSheetState extends State<ModelPickerSheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final chosen = context.read<AiModelBloc>().state.modelId;
    final query = _query.trim().toLowerCase();
    final matches = [
      for (final modelId in widget.modelIds)
        if (modelId.toLowerCase().contains(query)) modelId,
    ];
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: TextField(
              // On mobile the keyboard would cover the list right away.
              autofocus: isDesktop,
              autocorrect: false,
              textInputAction: TextInputAction.search,
              onChanged: (query) => setState(() => _query = query),
              decoration: const InputDecoration(
                hintText: 'Search models',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
            ),
          ),
          Flexible(
            child: ListView(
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
                      context.read<AiModelBloc>().add(ModelSelected(modelId));
                      Navigator.pop(context);
                    },
                  ),
                if (matches.isEmpty)
                  const ListTile(title: Text('No matching models')),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
