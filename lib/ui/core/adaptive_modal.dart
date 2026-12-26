import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

const _dialogWidth = 560.0;
const _dialogHeight = 640.0;

bool get isDesktop => switch (defaultTargetPlatform) {
  TargetPlatform.linux ||
  TargetPlatform.macOS ||
  TargetPlatform.windows => true,
  _ => false,
};

/// A bottom sheet on mobile, a dialog as tall as its content on desktop.
Future<T?> showAdaptiveModal<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  bool showDragHandle = false,
}) {
  if (!isDesktop) {
    return showModalBottomSheet<T>(
      context: context,
      showDragHandle: showDragHandle,
      isScrollControlled: true,
      useSafeArea: true,
      builder: builder,
    );
  }
  return showDialog<T>(
    context: context,
    builder: (context) => Dialog(
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxHeight: _dialogHeight),
        child: SizedBox(
          width: _dialogWidth,
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: showDragHandle ? 12 : 0),
            child: builder(context),
          ),
        ),
      ),
    ),
  );
}

/// A full screen on mobile, a dialog of a fixed size on desktop.
Route<T> adaptiveScreenRoute<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  bool barrierDismissible = true,
}) {
  if (!isDesktop) return MaterialPageRoute<T>(builder: builder);
  return DialogRoute<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    builder: (context) => Dialog(
      clipBehavior: Clip.antiAlias,
      child: SizedBox(
        width: _dialogWidth,
        height: _dialogHeight,
        child: builder(context),
      ),
    ),
  );
}
