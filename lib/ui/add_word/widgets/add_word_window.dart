import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'package:lexicon/data/repositories/draft_repository.dart';
import 'package:lexicon/data/repositories/settings_repository.dart';
import 'package:lexicon/domain/models/language.dart';
import 'package:lexicon/domain/use_cases/context/text_translator.dart';
import 'package:lexicon/domain/use_cases/word_queue.dart';
import 'package:lexicon/ui/core/adaptive_modal.dart';
import 'package:lexicon/ui/from_text/view_models/from_text_bloc.dart';
import 'package:lexicon/ui/from_text/widgets/selection_step.dart';
import 'package:lexicon/ui/from_text/widgets/text_step.dart';
import 'package:lexicon/ui/add_word/view_models/add_word_bloc.dart';
import 'package:lexicon/ui/add_word/widgets/word_step.dart';

enum AddWordStep { word, fromText }

class AddWordWindow extends StatefulWidget {
  const AddWordWindow({
    super.key,
    required this.language,
    this.initialStep = AddWordStep.word,
  });

  final Language language;
  final AddWordStep initialStep;

  /// Completes with [AddWordCompleted], [FromTextSaved] or nothing.
  static Future<Object?> show(
    BuildContext context,
    Language language, {
    AddWordStep step = AddWordStep.word,
  }) => showAdaptiveModal<Object>(
    context,
    maxDialogHeight: double.infinity,
    builder: (context) => MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => AddWordBloc(
            language: language,
            queue: context.read<WordQueue>(),
            drafts: context.read<DraftRepository>(),
          )..add(const AddWordOpened()),
        ),
        BlocProvider(
          create: (context) => FromTextBloc(
            language: language,
            translator: context.read<TextTranslator>(),
            settings: context.read<SettingsRepository>(),
            queue: context.read<WordQueue>(),
            drafts: context.read<DraftRepository>(),
          )..add(const FromTextOpened()),
        ),
      ],
      child: AddWordWindow(language: language, initialStep: step),
    ),
  );

  @override
  State<AddWordWindow> createState() => _AddWordWindowState();
}

class _AddWordWindowState extends State<AddWordWindow> {
  final _word = TextEditingController();
  final _text = TextEditingController();
  late AddWordStep _step = widget.initialStep;

  @override
  void dispose() {
    _word.dispose();
    _text.dispose();
    super.dispose();
  }

  void _restore(TextEditingController controller, String text) {
    if (controller.text.isNotEmpty) return;
    controller.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }

  void _close(Object result) {
    if (ModalRoute.of(context)?.isCurrent ?? false) {
      Navigator.pop(context, result);
    }
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<AddWordBloc, AddWordState>(
          listenWhen: (_, state) =>
              state is AddWordEditing && state.restored.isNotEmpty,
          listener: (_, state) =>
              _restore(_word, (state as AddWordEditing).restored),
        ),
        BlocListener<AddWordBloc, AddWordState>(
          listenWhen: (_, state) => state is AddWordCompleted,
          listener: (_, state) => _close(state),
        ),
        BlocListener<FromTextBloc, FromTextState>(
          listenWhen: (_, state) =>
              state is FromTextEntering && state.restored.isNotEmpty,
          listener: (_, state) =>
              _restore(_text, (state as FromTextEntering).restored),
        ),
        BlocListener<FromTextBloc, FromTextState>(
          listenWhen: (_, state) => state is FromTextSaved,
          listener: (_, state) => _close(state),
        ),
      ],
      child: switch (_step) {
        AddWordStep.word => WordStep(
          language: widget.language,
          controller: _word,
          onFromText: () => setState(() => _step = AddWordStep.fromText),
        ),
        AddWordStep.fromText => BlocBuilder<FromTextBloc, FromTextState>(
          builder: (context, state) => PopScope(
            canPop: state is! FromTextSelecting,
            onPopInvokedWithResult: (didPop, _) {
              if (!didPop) {
                context.read<FromTextBloc>().add(const FromTextBackRequested());
              }
            },
            child: switch (state) {
              FromTextEntering() => TextStep(controller: _text),
              FromTextSelecting() => SelectionStep(state),
              FromTextSaved() => const SizedBox.shrink(),
            },
          ),
        ),
      },
    );
  }
}
