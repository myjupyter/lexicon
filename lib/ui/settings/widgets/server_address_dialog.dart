import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'package:lexicon/domain/models/language_model.dart';
import 'package:lexicon/domain/models/server_address.dart';
import 'package:lexicon/ui/settings/view_models/ai_model_bloc.dart';

class ServerAddressDialog extends StatefulWidget {
  const ServerAddressDialog({super.key});

  static Future<void> show(BuildContext context) {
    final bloc = context.read<AiModelBloc>()..add(const AddressDialogOpened());
    return showDialog<void>(
      context: context,
      builder: (_) =>
          BlocProvider.value(value: bloc, child: const ServerAddressDialog()),
    );
  }

  @override
  State<ServerAddressDialog> createState() => _ServerAddressDialogState();
}

class _ServerAddressDialogState extends State<ServerAddressDialog> {
  late final _controller = TextEditingController(
    text: context.read<AiModelBloc>().state.address,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    if (_controller.text.trim().isEmpty) return;
    context.read<AiModelBloc>().add(AddressSubmitted(_controller.text));
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AiModelBloc, AiModelState>(
      listenWhen: (previous, current) =>
          previous.addressStatus == AddressStatus.checking &&
          current.addressStatus == AddressStatus.saved,
      listener: (context, _) => Navigator.pop(context),
      builder: (context, state) {
        final isChecking = state.addressStatus == AddressStatus.checking;
        return PopScope(
          canPop: !isChecking,
          child: AlertDialog(
            title: const Text('Server address'),
            content: TextField(
              controller: _controller,
              autofocus: true,
              enabled: !isChecking,
              autocorrect: false,
              enableSuggestions: false,
              keyboardType: TextInputType.url,
              onSubmitted: (_) => _save(),
              decoration: InputDecoration(
                labelText: 'Address',
                hintText: 'http://192.168.1.20:11434/v1',
                errorText: _errorText(state.addressError),
                errorMaxLines: 3,
              ),
            ),
            actions: [
              TextButton(
                onPressed: isChecking ? null : () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              ValueListenableBuilder(
                valueListenable: _controller,
                builder: (context, value, _) => FilledButton(
                  onPressed: isChecking || value.text.trim().isEmpty
                      ? null
                      : _save,
                  child: Text(isChecking ? 'Checking…' : 'Save'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  String? _errorText(Exception? error) => switch (error) {
    null => null,
    InvalidAddress() =>
      'Enter an address that starts with http:// or https://.',
    IncompatibleAddress() =>
      'This is not an OpenAI-compatible API. The address usually ends in /v1.',
    InsecureAddress() =>
      'Use https. Plain http works only on this device or your local network.',
    Network() => 'The server cannot be reached.',
    _ => 'The address could not be saved. Try again.',
  };
}
