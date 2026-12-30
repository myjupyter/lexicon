import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'package:lexicon/ui/core/adaptive_modal.dart';
import 'package:lexicon/ui/settings/view_models/ai_model_bloc.dart';
import 'package:lexicon/ui/settings/widgets/provider_logo.dart';

class ProviderPickerSheet extends StatelessWidget {
  const ProviderPickerSheet({super.key});

  static Future<void> show(BuildContext context) {
    final bloc = context.read<AiModelBloc>();
    return showAdaptiveModal<void>(
      context,
      showDragHandle: true,
      builder: (_) =>
          BlocProvider.value(value: bloc, child: const ProviderPickerSheet()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<AiModelBloc>();
    final chosen = bloc.state.provider;
    return ListView(
      shrinkWrap: true,
      children: [
        for (final provider in bloc.providers)
          ListTile(
            leading: ProviderLogo(provider),
            title: Text(provider.name),
            selected: provider == chosen,
            trailing: provider == chosen ? const Icon(Icons.check) : null,
            onTap: () {
              bloc.add(ProviderSelected(provider));
              Navigator.pop(context);
            },
          ),
      ],
    );
  }
}
