import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import 'package:lexicon/ui/core/pull_to_close.dart';
import 'package:lexicon/ui/core/window_width.dart';

const _dialogWidth = 560.0;
const _dialogHeight = 640.0;
const _buttonHeight = 48.0;

bool get isDesktop => switch (defaultTargetPlatform) {
  TargetPlatform.linux ||
  TargetPlatform.macOS ||
  TargetPlatform.windows => true,
  _ => false,
};

bool isSheet(BuildContext context) =>
    ModalRoute.of(context) is ModalBottomSheetRoute;

/// A bottom sheet in a narrow window, a dialog in a wide one.
Future<T?> showAdaptiveModal<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  bool showDragHandle = false,
  double maxDialogHeight = _dialogHeight,
}) {
  final navigator = Navigator.of(context, rootNavigator: true);
  final themes = InheritedTheme.capture(from: context, to: navigator.context);
  final window = _WindowButtons(child: Builder(builder: builder));
  return navigator.push<T>(
    isWideWindow(context)
        ? _DialogWindowRoute<T>(
            context: context,
            themes: themes,
            builder: (context) => Dialog(
              clipBehavior: Clip.antiAlias,
              child: ConstrainedBox(
                constraints: BoxConstraints(maxHeight: maxDialogHeight),
                child: SizedBox(
                  width: _dialogWidth,
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      vertical: showDragHandle ? 12 : 0,
                    ),
                    child: window,
                  ),
                ),
              ),
            ),
          )
        : _SheetWindowRoute<T>(
            capturedThemes: themes,
            barrierLabel: MaterialLocalizations.of(context)
                .modalBarrierDismissLabel,
            showDragHandle: showDragHandle,
            builder: (context) => Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.viewInsetsOf(context).bottom,
              ),
              child: PullToClose(child: window),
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

class _WindowButtons extends StatelessWidget {
  const _WindowButtons({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final buttons = ButtonStyle(
      minimumSize: const WidgetStatePropertyAll(Size(64, _buttonHeight)),
      textStyle: WidgetStatePropertyAll(
        theme.textTheme.labelLarge?.copyWith(
          fontSize: 15,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
    return Theme(
      data: theme.copyWith(
        filledButtonTheme: FilledButtonThemeData(style: buttons),
        textButtonTheme: TextButtonThemeData(
          style: buttons.merge(theme.textButtonTheme.style),
        ),
      ),
      child: child,
    );
  }
}

class _SheetWindowRoute<T> extends ModalBottomSheetRoute<T> {
  _SheetWindowRoute({
    required super.builder,
    super.capturedThemes,
    super.barrierLabel,
    super.showDragHandle,
  }) : super(isScrollControlled: true, useSafeArea: true);

  @override
  Widget buildModalBarrier() => _closingBarrier(this);
}

class _DialogWindowRoute<T> extends DialogRoute<T> {
  _DialogWindowRoute({
    required super.context,
    required super.builder,
    super.themes,
  });

  @override
  Widget buildModalBarrier() => _closingBarrier(this);
}

/// A tap outside closes the window even on a step that intercepts "back".
Widget _closingBarrier(ModalRoute<Object?> route) {
  final color = route.barrierColor!;
  return AnimatedModalBarrier(
    color: route.animation!.drive(
      ColorTween(
        begin: color.withValues(alpha: 0),
        end: color,
      ).chain(CurveTween(curve: route.barrierCurve)),
    ),
    semanticsLabel: route.barrierLabel,
    onDismiss: () => route.navigator?.pop(),
  );
}
