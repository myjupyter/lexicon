import 'package:material_ui/material_ui.dart';

import 'theme.dart';

const windowFieldPadding = EdgeInsets.fromLTRB(20, 20, 20, 20);

TextStyle? windowFieldStyle(BuildContext context) =>
    Theme.of(context).textTheme.bodyLarge
        ?.copyWith(fontWeight: FontWeight.w600, letterSpacing: 0);

const windowFieldBorder = OutlineInputBorder(borderRadius: fieldRadius);
