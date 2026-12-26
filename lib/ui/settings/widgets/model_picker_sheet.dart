import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../view_models/ai_model_bloc.dart';

class ModelPickerSheet extends StatelessWidget {
  const ModelPickerSheet({super.key, required this.modelIds});

  final List<String> modelIds;

  static Future<void> show(BuildContext context, List<String> modelIds) {
    final bloc = context.read<AiModelBloc>();
    return showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      useSafeArea: true,
      builder: (_) => BlocProvider.value(
        value: bloc,
        child: ModelPickerSheet(modelIds: modelIds),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final chosen = context.read<AiModelBloc>().state.modelId;
    return ListView(
      shrinkWrap: true,
      children: [
        for (final modelId in modelIds)
          ListTile(
            title: Text(modelId),
            selected: modelId == chosen,
            trailing: modelId == chosen ? const Icon(Icons.check) : null,
            onTap: () {
              context.read<AiModelBloc>().add(ModelSelected(modelId));
              Navigator.pop(context);
            },
          ),
      ],
    );
  }
}
