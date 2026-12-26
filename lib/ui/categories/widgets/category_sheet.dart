import 'package:material_ui/material_ui.dart';

class CategorySheet extends StatelessWidget {
  const CategorySheet({
    super.key,
    required this.title,
    required this.list,
    required this.onAdd,
    this.actions = const [],
  });

  final String title;
  final Widget list;
  final VoidCallback onAdd;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            title: Text(title, style: Theme.of(context).textTheme.titleMedium),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextButton(onPressed: onAdd, child: const Text('Add')),
                ...actions,
              ],
            ),
          ),
          Flexible(child: list),
        ],
      ),
    );
  }
}
