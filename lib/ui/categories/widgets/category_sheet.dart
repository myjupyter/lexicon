import 'package:material_ui/material_ui.dart';

class CategorySheet extends StatelessWidget {
  const CategorySheet({
    super.key,
    required this.list,
    required this.onCreate,
    this.header,
  });

  final Widget? header;
  final Widget list;
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ?header,
          Flexible(child: list),
          ListTile(
            leading: const Icon(Icons.add),
            title: const Text('New category'),
            onTap: onCreate,
          ),
        ],
      ),
    );
  }
}
