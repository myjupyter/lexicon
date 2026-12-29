import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../data/repositories/category_repository.dart';
import '../../../domain/models/category.dart';
import '../../../domain/models/language.dart';
import '../../core/search_field.dart';
import '../../core/theme.dart';
import '../../core/window_width.dart';
import '../view_models/categories_bloc.dart';
import 'category_dialog.dart';

const _dialogWidth = 560.0;
const _dialogHeight = 640.0;
const _sheetHeightFactor = 0.87;
const _pullToCloseDistance = 64.0;

Future<void> showCategoryWindow(
  BuildContext context, {
  required Language language,
  required Widget child,
}) {
  final repository = context.read<CategoryRepository>();
  Widget provide(Widget window) => BlocProvider(
    create: (_) =>
        CategoriesBloc(repository, language: language)
          ..add(const CategoriesRequested()),
    child: window,
  );
  final colors = Theme.of(context).colorScheme;
  if (!isWideWindow(context)) {
    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: colors.windowSurface,
      showDragHandle: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * _sheetHeightFactor,
          ),
          child: _PullToClose(child: provide(child)),
        ),
      ),
    );
  }
  return showDialog<void>(
    context: context,
    builder: (context) => Dialog(
      backgroundColor: colors.windowSurface,
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxHeight: _dialogHeight),
        child: SizedBox(
          width: _dialogWidth,
          child: Padding(
            padding: const EdgeInsets.only(top: 16),
            child: provide(child),
          ),
        ),
      ),
    ),
  );
}

class _PullToClose extends StatefulWidget {
  const _PullToClose({required this.child});

  final Widget child;

  @override
  State<_PullToClose> createState() => _PullToCloseState();
}

class _PullToCloseState extends State<_PullToClose> {
  double _pulled = 0;

  bool _onScroll(ScrollNotification notification) {
    if (notification.metrics.axis != Axis.vertical) return false;
    switch (notification) {
      case ScrollStartNotification():
        _pulled = 0;
      case OverscrollNotification(:final overscroll, dragDetails: _?):
        _pulled -= overscroll;
      case ScrollEndNotification() when _pulled > _pullToCloseDistance:
        _pulled = 0;
        Navigator.pop(context);
      default:
    }
    return false;
  }

  @override
  Widget build(BuildContext context) =>
      NotificationListener<ScrollNotification>(
        onNotification: _onScroll,
        child: widget.child,
      );
}

class CategoryWindow extends StatefulWidget {
  const CategoryWindow({
    super.key,
    required this.selected,
    required this.onToggle,
    required this.confirmLabel,
    required this.onConfirm,
    this.allWords,
    this.onCreated,
    this.onClear,
  });

  final Set<String> selected;
  final void Function(String categoryId, bool isSelected) onToggle;
  final String confirmLabel;
  final VoidCallback onConfirm;
  final ({int count, VoidCallback onSelected})? allWords;
  final ValueChanged<Category>? onCreated;
  final VoidCallback? onClear;

  @override
  State<CategoryWindow> createState() => _CategoryWindowState();
}

class _CategoryWindowState extends State<CategoryWindow> {
  final _query = TextEditingController();
  bool _isEditing = false;

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  Future<void> _create([String name = '']) async {
    final category = await CategoryDialog.show(
      context,
      language: context.read<CategoriesBloc>().language,
      initialName: name,
    );
    if (category != null && mounted) widget.onCreated?.call(category);
  }

  Future<void> _edit(Category category) => CategoryDialog.show(
    context,
    language: context.read<CategoriesBloc>().language,
    edited: category,
  );

  Future<void> _delete(Category category) async {
    final bloc = context.read<CategoriesBloc>();
    final isConfirmed = await showDialog<bool>(
      context: context,
      builder: (_) => _DeleteDialog(name: category.name),
    );
    if ((isConfirmed ?? false) && !bloc.isClosed) {
      bloc.add(CategoryDeletionConfirmed(category.id));
    }
  }

  void _confirm() {
    widget.onConfirm();
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CategoriesBloc, CategoriesState>(
      builder: (context, state) => LayoutBuilder(
        builder: (context, constraints) => ValueListenableBuilder(
          valueListenable: _query,
          builder: (context, value, _) {
            final fit = constraints.hasTightHeight
                ? FlexFit.tight
                : FlexFit.loose;
            final hasCategories =
                state is CategoriesLoaded && state.categories.isNotEmpty;
            final isEditing = _isEditing && hasCategories;
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _Header(
                  title: isEditing ? 'Edit categories' : 'Categories',
                  actions: [
                    if (hasCategories && !isEditing && widget.onClear != null)
                      TextButton(
                        onPressed: widget.onClear,
                        child: const Text('Clear'),
                      ),
                    if (hasCategories)
                      TextButton(
                        onPressed: () =>
                            setState(() => _isEditing = !isEditing),
                        child: Text(isEditing ? 'Done' : 'Edit'),
                      ),
                  ],
                ),
                ...switch (state) {
                  CategoriesLoading() => [
                    Flexible(
                      fit: fit,
                      child: const Padding(
                        padding: EdgeInsets.all(32),
                        child: Center(
                          heightFactor: 1,
                          child: CircularProgressIndicator(),
                        ),
                      ),
                    ),
                  ],
                  CategoriesLoaded(categories: []) => [
                    Flexible(
                      fit: fit,
                      child: _NoCategories(onCreate: _create),
                    ),
                  ],
                  CategoriesLoaded() => _list(
                    state,
                    value.text.trim(),
                    fit,
                    isEditing: isEditing,
                  ),
                },
              ],
            );
          },
        ),
      ),
    );
  }

  List<Widget> _list(
    CategoriesLoaded state,
    String query,
    FlexFit fit, {
    required bool isEditing,
  }) {
    final matches = [
      for (final category in state.categories)
        if (category.matches(query)) category,
    ];
    return [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
        child: SearchField(
          controller: _query,
          hint: 'Search categories',
          height: 48,
          leading: const Icon(Icons.search),
        ),
      ),
      Flexible(
        fit: fit,
        child: matches.isEmpty
            ? _NothingFound(query: query, onCreate: () => _create(query))
            : ListView(
                shrinkWrap: true,
                physics: _isSheet(context)
                    ? const ClampingScrollPhysics()
                    : null,
                children: [
                  if (widget.allWords case final allWords? when !isEditing)
                    _SelectionRow(
                      label: 'All words',
                      count: allWords.count,
                      isSelected: !state.categories.any(
                        (category) => widget.selected.contains(category.id),
                      ),
                      onChanged: (_) => allWords.onSelected(),
                    ),
                  for (final category in matches)
                    if (isEditing)
                      _EditRow(
                        category: category,
                        count: state.wordCounts[category.id]!,
                        onEdit: () => _edit(category),
                        onDelete: () => _delete(category),
                      )
                    else
                      _SelectionRow(
                        label: category.label,
                        count: state.wordCounts[category.id]!,
                        isSelected: widget.selected.contains(category.id),
                        onChanged: (isSelected) =>
                            widget.onToggle(category.id, isSelected),
                      ),
                ],
              ),
      ),
      if (matches.isNotEmpty)
        _Footer(
          children: isEditing
              ? [
                  FilledButton(
                    onPressed: _create,
                    child: const Text('New category'),
                  ),
                ]
              : [
                  _SecondaryButton(label: 'New category', onPressed: _create),
                  FilledButton(
                    onPressed: _confirm,
                    child: Text(widget.confirmLabel),
                  ),
                ],
        ),
    ];
  }
}

bool _isSheet(BuildContext context) =>
    ModalRoute.of(context) is ModalBottomSheetRoute;

class _Header extends StatelessWidget {
  const _Header({required this.title, this.actions = const []});

  final String title;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final isSheet = _isSheet(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(isSheet ? 24 : 8, 0, 8, 0),
      child: Row(
        spacing: 8,
        children: [
          if (!isSheet)
            IconButton(
              tooltip: 'Close',
              icon: const Icon(Icons.close),
              onPressed: () => Navigator.pop(context),
            ),
          Expanded(
            child: Text(
              title,
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
          ),
          ...actions,
        ],
      ),
    );
  }
}

class _SelectionRow extends StatelessWidget {
  const _SelectionRow({
    required this.label,
    required this.count,
    required this.isSelected,
    required this.onChanged,
  });

  final String label;
  final int count;
  final bool isSelected;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return CheckboxListTile(
      controlAffinity: ListTileControlAffinity.leading,
      contentPadding: const EdgeInsets.symmetric(horizontal: 24),
      title: Text(
        label,
        style: Theme.of(context).textTheme.bodyLarge
            ?.copyWith(fontWeight: FontWeight.w800),
      ),
      secondary: _Count(count),
      value: isSelected,
      onChanged: (isSelected) => onChanged(isSelected!),
    );
  }
}

class _EditRow extends StatelessWidget {
  const _EditRow({
    required this.category,
    required this.count,
    required this.onEdit,
    required this.onDelete,
  });

  final Category category;
  final int count;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.only(left: 24, right: 12),
      title: Text(
        category.label,
        style: Theme.of(context).textTheme.bodyLarge
            ?.copyWith(fontWeight: FontWeight.w800),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 4,
        children: [
          _Count(count),
          const SizedBox(width: 8),
          IconButton(
            tooltip: 'Edit ${category.name}',
            icon: const Icon(Icons.edit_outlined),
            onPressed: onEdit,
          ),
          IconButton(
            tooltip: 'Delete ${category.name}',
            icon: const Icon(Icons.delete_outline),
            onPressed: onDelete,
          ),
        ],
      ),
    );
  }
}

class _Count extends StatelessWidget {
  const _Count(this.count);

  final int count;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text(
      '$count',
      style: theme.textTheme.bodyMedium?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
  }
}

class _DeleteDialog extends StatelessWidget {
  const _DeleteDialog({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return AlertDialog(
      backgroundColor: colors.windowSurface,
      title: Text(
        'Delete “$name”?',
        style: theme.textTheme.headlineSmall?.copyWith(
          fontWeight: FontWeight.w800,
        ),
      ),
      content: Text(
        'Words in this category will stay in All words.',
        style: TextStyle(color: colors.onSurfaceVariant),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: colors.error,
            foregroundColor: colors.onError,
            minimumSize: const Size(88, 48),
          ),
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Delete'),
        ),
      ],
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        spacing: 12,
        children: [
          for (final child in children)
            Expanded(child: SizedBox(height: 48, child: child)),
        ],
      ),
    );
  }
}

class _SecondaryButton extends StatelessWidget {
  const _SecondaryButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return FilledButton(
      style: FilledButton.styleFrom(
        backgroundColor: colors.surfaceContainerHigh,
        foregroundColor: colors.accentText,
      ),
      onPressed: onPressed,
      child: Text(label),
    );
  }
}

class _NoCategories extends StatelessWidget {
  const _NoCategories({required this.onCreate});

  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 16,
        children: [
          const Text('No categories yet'),
          FilledButton(onPressed: onCreate, child: const Text('New category')),
        ],
      ),
    );
  }
}

class _NothingFound extends StatelessWidget {
  const _NothingFound({required this.query, required this.onCreate});

  final String query;
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 24,
        children: [
          Text(
            'No categories found',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          OutlinedButton(
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(56),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            onPressed: onCreate,
            child: Text('+ Create “$query”'),
          ),
        ],
      ),
    );
  }
}
