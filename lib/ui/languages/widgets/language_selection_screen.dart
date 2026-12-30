import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'package:lexicon/domain/models/language_profile.dart';
import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/ui/core/flat_card.dart';
import 'package:lexicon/ui/core/language_flag.dart';
import 'package:lexicon/ui/core/lexicon_logo.dart';
import 'package:lexicon/ui/core/page_app_bar.dart';
import 'package:lexicon/ui/core/theme.dart';
import 'package:lexicon/ui/languages/view_models/languages_bloc.dart';

class LanguageSelectionScreen extends StatefulWidget {
  const LanguageSelectionScreen({super.key, this.studied = const []});

  static Route<void> route(List<Language> studied) => MaterialPageRoute(
    builder: (_) => LanguageSelectionScreen(studied: studied),
  );

  final List<Language> studied;

  @override
  State<LanguageSelectionScreen> createState() =>
      _LanguageSelectionScreenState();
}

class _LanguageSelectionScreenState extends State<LanguageSelectionScreen> {
  final _chosen = <Language>{};

  bool get _isAdding => widget.studied.isNotEmpty;

  late final _offered = [
    for (final language in Language.studiable)
      if (!widget.studied.contains(language)) language,
  ];

  void _toggle(Language language) => setState(() {
    if (!_chosen.remove(language)) _chosen.add(language);
  });

  void _submit() {
    context.read<LanguagesBloc>().add(
      LanguagesChosen({...widget.studied, ..._chosen}),
    );
    if (ModalRoute.canPopOf(context) ?? false) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PageAppBar(
        title: _isAdding ? 'Add language' : 'Languages you study',
      ),
      body: Column(
        children: [
          if (!_isAdding)
            const Padding(
              padding: EdgeInsets.all(16),
              child: LexiconLogo(size: 56),
            ),
          Expanded(
            child: GridView.extent(
              maxCrossAxisExtent: 220,
              padding: const EdgeInsets.all(16),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              children: [
                for (final language in _offered)
                  _LanguageCard(
                    language: language,
                    isChosen: _chosen.contains(language),
                    onTap: () => _toggle(language),
                  ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton(
            onPressed: _chosen.isEmpty ? null : _submit,
            child: const Text('Continue'),
          ),
        ),
      ),
    );
  }
}

class _LanguageCard extends StatelessWidget {
  const _LanguageCard({
    required this.language,
    required this.isChosen,
    required this.onTap,
  });

  final Language language;
  final bool isChosen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      button: true,
      selected: isChosen,
      child: FlatCard(
        color: isChosen ? theme.colorScheme.secondaryContainer : null,
        child: InkWell(
          onTap: onTap,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: 8,
                children: [
                  LanguageFlag(language, width: 64),
                  Text(
                    profileFor(language).endonym,
                    style: theme.textTheme.titleMedium,
                  ),
                ],
              ),
              if (isChosen)
                PositionedDirectional(
                  top: 8,
                  end: 8,
                  child: Icon(
                    Icons.check_circle,
                    color: theme.colorScheme.accentText,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
