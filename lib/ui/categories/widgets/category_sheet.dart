import 'package:material_ui/material_ui.dart';

import '../../../domain/models/category.dart';
import 'category_search.dart';

class CategorySheet extends StatelessWidget {
  const CategorySheet({
    super.key,
    required this.categories,
    required this.itemBuilder,
    required this.onAdd,
    this.title,
    this.actions = const [],
    this.leading = const [],
  });

  final String? title;
  final List<Category> categories;
  final Widget Function(BuildContext context, Category category) itemBuilder;
  final VoidCallback onAdd;
  final List<Widget> actions;
  final List<Widget> leading;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: CategorySearch(
        categories: categories,
        itemBuilder: itemBuilder,
        leading: leading,
        builder: (context, searchToggle, list) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: title == null ? searchToggle : null,
              title: switch (title) {
                null => null,
                final title => Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              },
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (title != null) ?searchToggle,
                  TextButton(onPressed: onAdd, child: const Text('Add')),
                  ...actions,
                ],
              ),
            ),
            Flexible(child: list),
          ],
        ),
      ),
    );
  }
}
