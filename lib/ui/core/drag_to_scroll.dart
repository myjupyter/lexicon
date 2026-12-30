import 'dart:ui' show PointerDeviceKind;

import 'package:material_ui/material_ui.dart';

class DragToScroll extends StatelessWidget {
  const DragToScroll({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ScrollConfiguration(
      behavior: ScrollConfiguration.of(context).copyWith(
        dragDevices: PointerDeviceKind.values.toSet(),
        scrollbars: false,
      ),
      child: child,
    );
  }
}
