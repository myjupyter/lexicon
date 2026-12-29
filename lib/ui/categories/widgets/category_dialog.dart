import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../data/repositories/category_repository.dart';
import '../../../domain/models/category.dart';
import '../../../domain/models/language.dart';
import '../view_models/category_form_bloc.dart';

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
    return showDialog<Category>(
      context: context,
      builder: (_) => BlocProvider(
        create: (_) => CategoryFormBloc(
          categories: categories,
          language: language,
          editedId: edited?.id,
        ),
        child: CategoryDialog(edited: edited, initialName: initialName),
      ),
    );
  }

  @override
  State<CategoryDialog> createState() => _CategoryDialogState();
}

class _CategoryDialogState extends State<CategoryDialog> {
  late final _name = TextEditingController(
    text:
        widget.edited?.name ??
        widget.initialName.characters.take(Category.maxNameLength).toString(),
  );
  late final _icon = TextEditingController(text: widget.edited?.icon);

  @override
  void dispose() {
    _name.dispose();
    _icon.dispose();
    super.dispose();
  }

  void _save() => context.read<CategoryFormBloc>().add(
    CategoryFormSubmitted(name: _name.text, icon: _icon.text),
  );

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<CategoryFormBloc, CategoryFormState>(
      listener: (context, state) {
        if (state case CategoryFormSaved(:final category)) {
          Navigator.pop(context, category);
        }
      },
      builder: (context, state) => AlertDialog(
        title: Text(widget.edited == null ? 'New category' : 'Edit category'),
        scrollable: true,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 16,
          children: [
            TextField(
              controller: _name,
              autofocus: true,
              maxLength: Category.maxNameLength,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
              onChanged: (_) => context.read<CategoryFormBloc>().add(
                const CategoryFormNameChanged(),
              ),
              onEditingComplete: () {},
              onSubmitted: (_) => _save(),
              decoration: InputDecoration(
                labelText: 'Name',
                border: const OutlineInputBorder(),
                errorText: _errorText(state),
                errorMaxLines: 2,
              ),
            ),
            TextField(
              controller: _icon,
              maxLength: 1,
              autocorrect: false,
              enableSuggestions: false,
              decoration: const InputDecoration(
                labelText: 'Emoji Icon (optional)',
                border: OutlineInputBorder(),
                counterText: '',
              ),
            ),
          ],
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
              child: const Text('Save'),
            ),
          ),
        ],
      ),
    );
  }

  String? _errorText(CategoryFormState state) => switch (state) {
    CategoryFormFailed(failure: CategoryFormFailure.nameTaken) =>
      'This name is taken.',
    CategoryFormFailed(failure: CategoryFormFailure.unexpected) =>
      'Something went wrong.',
    _ => null,
  };
}
