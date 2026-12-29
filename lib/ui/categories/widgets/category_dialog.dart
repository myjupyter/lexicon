import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../data/repositories/category_repository.dart';
import '../../../domain/models/category.dart';
import '../../../domain/models/emoji_catalog.dart';
import '../../../domain/models/language.dart';
import '../../core/theme.dart';
import '../view_models/category_form_bloc.dart';
import 'emoji_dialog.dart';
import 'emoji_tile.dart';

class CategoryDialog extends StatefulWidget {
  const CategoryDialog({super.key, this.edited, this.initialName = ''});

  final Category? edited;
  final String initialName;

  static Future<Category?> show(
    BuildContext context, {
    required Language language,
    Category? edited,
    String initialName = '',
  }) {
    final categories = context.read<CategoryRepository>();
    final catalog = context.read<EmojiCatalog>();
    return showDialog<Category>(
      context: context,
      builder: (_) => BlocProvider(
        create: (_) => CategoryFormBloc(
          categories: categories,
          catalog: catalog,
          language: language,
          edited: edited,
          initialName: initialName,
        )..add(const CategoryFormStarted()),
        child: CategoryDialog(edited: edited, initialName: initialName),
      ),
    );
  }

  @override
  State<CategoryDialog> createState() => _CategoryDialogState();
}

class _CategoryDialogState extends State<CategoryDialog> {
  static const _contentWidth = 272.0;

  late final _name = TextEditingController(
    text:
        widget.edited?.name ??
        widget.initialName.characters.take(Category.maxNameLength).toString(),
  );

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _save() =>
      context.read<CategoryFormBloc>().add(CategoryFormSubmitted(_name.text));

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final border = OutlineInputBorder(borderRadius: BorderRadius.circular(12));
    return BlocConsumer<CategoryFormBloc, CategoryFormState>(
      listener: (context, state) {
        if (state case CategoryFormSaved(:final category)) {
          Navigator.pop(context, category);
        }
      },
      builder: (context, state) => AlertDialog(
        backgroundColor: colors.windowSurface,
        title: Text(
          widget.edited == null ? 'New category' : 'Edit category',
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        scrollable: true,
        content: SizedBox(
          width: _contentWidth,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8,
            children: [
              _label('Name', colors.accentText),
              TextField(
                controller: _name,
                autofocus: true,
                maxLength: Category.maxNameLength,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.done,
                onChanged: (name) => context.read<CategoryFormBloc>().add(
                  CategoryFormNameChanged(name),
                ),
                onEditingComplete: () {},
                onSubmitted: (_) => _save(),
                decoration: InputDecoration(
                  border: border,
                  focusedBorder: border.copyWith(
                    borderSide: BorderSide(color: colors.accentText, width: 2),
                  ),
                  errorText: _errorText(state),
                  errorMaxLines: 2,
                ),
              ),
              _label(_emojiTitle(state.emoji), colors.onSurfaceVariant),
              _EmojiRow(choice: state.emoji),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ValueListenableBuilder(
            valueListenable: _name,
            builder: (context, value, _) => FilledButton(
              onPressed:
                  state is CategoryFormSaving || value.text.trim().isEmpty
                  ? null
                  : _save,
              style: FilledButton.styleFrom(minimumSize: const Size(88, 48)),
              child: const Text('Save'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _label(String text, Color color) => Text(
    text,
    style: Theme.of(context).textTheme.labelLarge?.copyWith(color: color),
  );

  String _emojiTitle(EmojiChoice choice) => switch (choice.suggestedFor) {
    _ when widget.edited != null => 'Emoji',
    null => 'Emoji (optional)',
    final name => 'Suggested for “$name”',
  };

  String? _errorText(CategoryFormState state) => switch (state) {
    CategoryFormFailed(failure: CategoryFormFailure.nameTaken) =>
      'This name is taken.',
    CategoryFormFailed(failure: CategoryFormFailure.unexpected) =>
      'Something went wrong.',
    _ => null,
  };
}

class _EmojiRow extends StatelessWidget {
  const _EmojiRow({required this.choice});

  final EmojiChoice choice;

  Future<void> _chooseFromAll(BuildContext context) async {
    final form = context.read<CategoryFormBloc>();
    final pick = await EmojiDialog.show(context, selected: choice.selected);
    if (pick != null && !form.isClosed) {
      form.add(CategoryFormEmojiChosen(pick.emoji));
    }
  }

  @override
  Widget build(BuildContext context) {
    void choose(String? emoji) =>
        context.read<CategoryFormBloc>().add(CategoryFormEmojiChosen(emoji));
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        EmojiTile(
          isSelected: choice.selected == null,
          onTap: () => choose(null),
          child: Icon(
            Icons.block,
            semanticLabel: 'No emoji',
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        for (final emoji in choice.offered)
          EmojiTile.glyph(
            emoji,
            isSelected: choice.selected == emoji,
            onTap: () => choose(emoji),
          ),
        EmojiTile(
          onTap: () => _chooseFromAll(context),
          child: Icon(
            Icons.add,
            semanticLabel: 'All emoji',
            color: Theme.of(context).colorScheme.accentText,
          ),
        ),
      ],
    );
  }
}
