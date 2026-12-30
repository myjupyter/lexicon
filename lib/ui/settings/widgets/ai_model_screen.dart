import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:lexicon/data/repositories/settings_repository.dart';
import 'package:lexicon/domain/models/language_model.dart';
import 'package:lexicon/domain/models/pipeline.dart';
import 'package:lexicon/ui/core/bottom_safe_padding.dart';
import 'package:lexicon/ui/core/page_app_bar.dart';
import 'package:lexicon/ui/core/run_state_text.dart';
import 'package:lexicon/ui/core/section_title.dart';
import 'package:lexicon/ui/core/theme.dart';
import 'package:lexicon/ui/settings/view_models/ai_model_bloc.dart';
import 'package:lexicon/ui/settings/widgets/api_key_dialog.dart';
import 'package:lexicon/ui/settings/widgets/model_id_dialog.dart';
import 'package:lexicon/ui/settings/widgets/model_picker_sheet.dart';
import 'package:lexicon/ui/settings/widgets/provider_logo.dart';
import 'package:lexicon/ui/settings/widgets/provider_picker_sheet.dart';
import 'package:lexicon/ui/settings/widgets/server_address_dialog.dart';

class AiModelScreen extends StatelessWidget {
  const AiModelScreen({super.key});

  static Route<void> route() => MaterialPageRoute(
    builder: (context) => BlocProvider(
      create: (context) =>
          AiModelBloc(context.read<SettingsRepository>())
            ..add(const AiModelOpened()),
      child: const AiModelScreen(),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const PageAppBar(title: 'AI model'),
      body: BlocBuilder<AiModelBloc, AiModelState>(
        builder: (context, state) => state.isLoading
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: EdgeInsets.only(bottom: bottomSafePadding(context, 0)),
                children: [
                  const SectionTitle('Provider'),
                  ListTile(
                    leading: ProviderLogo(state.provider!),
                    title: Text(state.provider!.name),
                    trailing: const Icon(Icons.arrow_drop_down),
                    onTap: () => ProviderPickerSheet.show(context),
                  ),
                  if (state.provider!.hasCustomAddress)
                    _AddressTile(address: state.address),
                  _ApiKeyTile(state: state),
                  if (state.provider!.keyGuideUrl case final url?)
                    _KeyGuideLink(url: url),
                  _DataNotice(text: state.provider!.dataNotice),
                  const Divider(),
                  const SectionTitle('Model'),
                  _ModelTile(state: state),
                  if (state.models case ModelListFailed(:final error))
                    _ModelListFailure(
                      error: error,
                      isOwnServer: state.provider!.hasCustomAddress,
                    ),
                  const Divider(),
                  const SectionTitle('Connection'),
                  _ConnectionCheckSection(state: state),
                ],
              ),
      ),
    );
  }
}

String _providerErrorText(
  LanguageModelException error, {
  required bool isOwnServer,
}) => switch (error) {
  Network() when isOwnServer => 'The server cannot be reached',
  EmptyResponse() when isOwnServer =>
    'The server does not answer like an OpenAI-compatible API',
  _ => stepErrorText(switch (error) {
    InvalidKey() => StepError.invalidKey,
    ModelUnavailable() => StepError.modelUnavailable,
    RateLimited() => StepError.rateLimited,
    RegionUnsupported() => StepError.regionUnsupported,
    Network() => StepError.network,
    Blocked() => StepError.blocked,
    Truncated() || EmptyResponse() || ServerError() => StepError.serverError,
  }),
};

class _AddressTile extends StatelessWidget {
  const _AddressTile({required this.address});

  final String? address;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: const Icon(Icons.dns_outlined),
      title: Text(address ?? 'No server address'),
      subtitle: Text(address == null ? 'Tap to add it' : 'Server address'),
      trailing: Icon(address == null ? Icons.add : Icons.edit_outlined),
      onTap: () => ServerAddressDialog.show(context),
    );
  }
}

class _ApiKeyTile extends StatelessWidget {
  const _ApiKeyTile({required this.state});

  final AiModelState state;

  @override
  Widget build(BuildContext context) {
    final maskedApiKey = state.maskedApiKey;
    return ListTile(
      leading: const Icon(Icons.key),
      title: Text(maskedApiKey ?? 'Not set'),
      subtitle: Text(switch (maskedApiKey) {
        null when state.provider!.requiresKey => 'Tap to add a key',
        null => 'The key is optional',
        _ when state.provider!.hasCustomAddress => 'Saved',
        _ => 'Verified',
      }),
      trailing: Icon(maskedApiKey == null ? Icons.add : Icons.edit_outlined),
      enabled: !state.isAddressMissing,
      onTap: () => ApiKeyDialog.show(context),
    );
  }
}

class _KeyGuideLink extends StatelessWidget {
  const _KeyGuideLink({required this.url});

  final String url;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: const Icon(Icons.help_outline),
      title: const Text('How to get a key'),
      trailing: const Icon(Icons.open_in_new),
      onTap: () =>
          launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication),
    );
  }
}

class _DataNotice extends StatelessWidget {
  const _DataNotice({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: const Icon(Icons.info_outline),
      subtitle: Text(text),
    );
  }
}

class _ModelTile extends StatelessWidget {
  const _ModelTile({required this.state});

  final AiModelState state;

  @override
  Widget build(BuildContext context) {
    final models = state.models;
    final listed = switch (models) {
      ModelListLoaded(:final modelIds) when modelIds.isNotEmpty => modelIds,
      _ => null,
    };
    return ListTile(
      leading: const Icon(Icons.memory),
      title: Text(state.modelId ?? 'Choose a model'),
      subtitle: state.isAddressMissing
          ? const Text('Add the server address first')
          : state.isModelUnlisted
          ? Text(
              'Not available from this provider',
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            )
          : state.modelId == null && state.canListModels
          ? const Text('A model is needed to use AI')
          : null,
      trailing: models is ModelListLoading
          ? const SizedBox.square(
              dimension: 24,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : Icon(listed == null ? Icons.edit_outlined : Icons.arrow_drop_down),
      enabled: !state.isAddressMissing,
      onTap: () => listed == null
          ? ModelIdDialog.show(context)
          : ModelPickerSheet.show(context, listed),
    );
  }
}

class _ModelListFailure extends StatelessWidget {
  const _ModelListFailure({required this.error, required this.isOwnServer});

  final LanguageModelException error;
  final bool isOwnServer;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.error;
    return ListTile(
      leading: Icon(Icons.error_outline, color: color),
      title: Text(
        _providerErrorText(error, isOwnServer: isOwnServer),
        style: TextStyle(color: color),
      ),
      trailing: TextButton(
        onPressed: () =>
            context.read<AiModelBloc>().add(const ModelListRequested()),
        child: const Text('Try again'),
      ),
    );
  }
}

class _ConnectionCheckSection extends StatelessWidget {
  const _ConnectionCheckSection({required this.state});

  final AiModelState state;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isRunning = state.check is CheckRunning;
    final result = switch (state.check) {
      CheckNotRun() || CheckRunning() => null,
      CheckSucceeded() => (
        Icons.check_circle_outline,
        colors.accentText,
        'The connection works',
      ),
      CheckFailed(:final error) => (
        Icons.error_outline,
        colors.error,
        _providerErrorText(
          error,
          isOwnServer: state.provider!.hasCustomAddress,
        ),
      ),
    };
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          FilledButton.tonal(
            onPressed: !state.canCheck || isRunning
                ? null
                : () => context.read<AiModelBloc>().add(
                    const ConnectionCheckRequested(),
                  ),
            child: Text(isRunning ? 'Checking…' : 'Check'),
          ),
          if (result case (final icon, final color, final text))
            Semantics(
              liveRegion: true,
              child: Row(
                spacing: 8,
                children: [
                  Icon(icon, color: color),
                  Expanded(
                    child: Text(text, style: TextStyle(color: color)),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
