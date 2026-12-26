import 'package:material_ui/material_ui.dart';

import '../../../domain/models/category.dart';

class CategorySearch extends StatefulWidget {
  const CategorySearch({
    super.key,
    required this.categories,
    required this.itemBuilder,
    required this.builder,
    this.leading = const [],
    this.padding = EdgeInsets.zero,
  });

  final List<Category> categories;
  final Widget Function(BuildContext context, Category category) itemBuilder;
  final Widget Function(BuildContext context, Widget? toggle, Widget list)
  builder;
  final List<Widget> leading;
  final EdgeInsetsGeometry padding;

  @override
  State<CategorySearch> createState() => _CategorySearchState();
}

class _CategorySearchState extends State<CategorySearch> {
  final _query = TextEditingController();
  bool _isOpen = false;

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  void _toggle() => setState(() {
    _isOpen = !_isOpen;
    _query.clear();
  });

  @override
  Widget build(BuildContext context) {
    final isSearchable = widget.categories.isNotEmpty;
    return widget.builder(
      context,
      isSearchable
          ? IconButton(
              tooltip: _isOpen ? 'Close search' : 'Search categories',
              icon: Icon(_isOpen ? Icons.search_off : Icons.search),
              onPressed: _toggle,
            )
          : null,
      Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_isOpen && isSearchable)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: TextField(
                controller: _query,
                autofocus: true,
                autocorrect: false,
                textInputAction: TextInputAction.search,
                decoration: const InputDecoration(
                  hintText: 'Search categories',
                  border: OutlineInputBorder(),
                ),
              ),
            ),
          Flexible(
            child: ValueListenableBuilder(
              valueListenable: _query,
              builder: (context, value, _) {
                final matches = [
                  for (final category in widget.categories)
                    if (category.matches(value.text)) category,
                ];
                return ListView(
                  shrinkWrap: true,
                  padding: widget.padding,
                  children: [
                    ...widget.leading,
                    for (final category in matches)
                      widget.itemBuilder(context, category),
                    if (matches.isEmpty && isSearchable)
                      const ListTile(title: Text('No matching categories')),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
