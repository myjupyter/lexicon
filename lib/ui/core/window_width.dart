import 'package:material_ui/material_ui.dart';

const wideWindowWidth = 600.0;

bool isWideWindow(BuildContext context) =>
    MediaQuery.sizeOf(context).width >= wideWindowWidth;
