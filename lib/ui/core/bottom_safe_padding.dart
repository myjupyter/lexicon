import 'package:material_ui/material_ui.dart';

double bottomSafePadding(BuildContext context, [double spacing = 16]) =>
    spacing + MediaQuery.paddingOf(context).bottom;
