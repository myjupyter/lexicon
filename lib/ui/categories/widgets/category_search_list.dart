import 'package:material_ui/material_ui.dart';

import '../../../domain/models/category.dart';

class CategorySearchList extends StatefulWidget {
  const CategorySearchList({
    super.key,
    required this.categories,
    required this.itemBuilder,
    this.leading = const [],
    this.padding = EdgeInsets.zero,
  });

  final List<Category> categories;
  final Widget Function(BuildContext context, Category category) itemBuilder;
  final List<Widget> leading;
  final EdgeInsetsGeometry padding;

  @override
  State<CategorySearchList> createState() => _CategorySearchListState();
}

class _CategorySearchListState extends State<CategorySearchList> {
  final _query = TextEditingController();

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.categories.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: TextField(
              controller: _query,
              autocorrect: false,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Search categories',
                prefixIcon: const Icon(Icons.search),
                border: const OutlineInputBorder(),
                suffixIcon: ValueListenableBuilder(
                  valueListenable: _query,
                  builder: (context, value, _) => value.text.isEmpty
                      ? const SizedBox.shrink()
                      : IconButton(
                          tooltip: 'Clear search',
                          icon: const Icon(Icons.close),
                          onPressed: _query.clear,
                        ),
                ),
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
              final hasNoMatches =
                  matches.isEmpty && widget.categories.isNotEmpty;
              return ListView(
                shrinkWrap: true,
                padding: widget.padding,
                children: [
                  ...widget.leading,
                  for (final category in matches)
                    widget.itemBuilder(context, category),
                  if (hasNoMatches)
                    const ListTile(title: Text('No matching categories')),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}
