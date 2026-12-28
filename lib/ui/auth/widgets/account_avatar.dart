import 'package:material_ui/material_ui.dart';

class AccountAvatar extends StatelessWidget {
  const AccountAvatar({super.key, this.photoUrl});

  final String? photoUrl;

  @override
  Widget build(BuildContext context) {
    final url = photoUrl;
    return CircleAvatar(
      foregroundImage: url == null ? null : NetworkImage(url),
      onForegroundImageError: url == null ? null : (_, _) {},
      child: const Icon(Icons.person_outline),
    );
  }
}
