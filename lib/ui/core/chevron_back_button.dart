import 'package:material_ui/material_ui.dart';

class ChevronBackButton extends StatelessWidget {
  const ChevronBackButton({super.key});

  @override
  Widget build(BuildContext context) {
    return ActionIconTheme(
      data: ActionIconThemeData(
        backButtonIconBuilder: (_) =>
            const Icon(Icons.arrow_back_ios_new, size: 20),
      ),
      child: const BackButton(),
    );
  }
}
