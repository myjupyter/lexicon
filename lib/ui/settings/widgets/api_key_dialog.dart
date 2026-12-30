import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'package:lexicon/domain/models/language_model.dart';
import 'package:lexicon/ui/settings/view_models/ai_model_bloc.dart';

class ApiKeyDialog extends StatefulWidget {
  const ApiKeyDialog({super.key});

  static Future<void> show(BuildContext context) {
    final bloc = context.read<AiModelBloc>()..add(const ApiKeyDialogOpened());
    return showDialog<void>(
      context: context,
      builder: (_) =>
          BlocProvider.value(value: bloc, child: const ApiKeyDialog()),
    );
  }

  @override
  State<ApiKeyDialog> createState() => _ApiKeyDialogState();
}

class _ApiKeyDialogState extends State<ApiKeyDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _paste() async {
    final clipboard = await Clipboard.getData(Clipboard.kTextPlain);
    final text = clipboard?.text?.trim();
    if (mounted && text != null) _controller.text = text;
  }

  void _save() {
    if (_controller.text.trim().isEmpty) return;
    context.read<AiModelBloc>().add(ApiKeySubmitted(_controller.text));
  }

  void _remove() {
    context.read<AiModelBloc>().add(const ApiKeyRemoved());
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AiModelBloc, AiModelState>(
      listenWhen: (previous, current) =>
          previous.apiKeyStatus == ApiKeyStatus.verifying &&
          current.apiKeyStatus == ApiKeyStatus.saved,
      listener: (context, _) => Navigator.pop(context),
      builder: (context, state) {
        final isVerifying = state.apiKeyStatus == ApiKeyStatus.verifying;
        return PopScope(
          canPop: !isVerifying,
          child: AlertDialog(
            title: Text('${state.provider!.name} API key'),
            content: TextField(
              controller: _controller,
              autofocus: true,
              enabled: !isVerifying,
              autocorrect: false,
              enableSuggestions: false,
              onSubmitted: (_) => _save(),
              decoration: InputDecoration(
                labelText: 'API key',
                errorText: _errorText(state.apiKeyError, state.provider!.name),
                errorMaxLines: 3,
                suffixIcon: IconButton(
                  tooltip: 'Paste',
                  icon: const Icon(Icons.content_paste),
                  onPressed: _paste,
                ),
              ),
            ),
            actions: [
              if (state.maskedApiKey != null)
                TextButton(
                  onPressed: isVerifying ? null : _remove,
                  child: const Text('Remove'),
                ),
              TextButton(
                onPressed: isVerifying ? null : () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              ValueListenableBuilder(
                valueListenable: _controller,
                builder: (context, value, _) => FilledButton(
                  onPressed: isVerifying || value.text.trim().isEmpty
                      ? null
                      : _save,
                  child: Text(isVerifying ? 'Checking…' : 'Save'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  String? _errorText(LanguageModelException? error, String providerName) =>
      switch (error) {
        null => null,
        InvalidKey() => 'This API key is invalid or the balance has no money.',
        RegionUnsupported() => '$providerName is unavailable in your region.',
        Network() => 'An internet connection is needed to verify the key.',
        RateLimited() => 'Too many requests. Try again later.',
        Blocked() ||
        Truncated() ||
        EmptyResponse() ||
        ModelUnavailable() ||
        ServerError() => 'The key could not be verified. Try again later.',
      };
}
