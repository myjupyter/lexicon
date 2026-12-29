import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'pull_to_close.dart';
import 'window_width.dart';

const _dialogWidth = 560.0;
const _headerHeight = 48.0;
const _buttonHeight = 48.0;
const _fadeHeight = 40.0;
const _minLayoutHeight = 320.0;

Future<T?> showWindow<T>(
  BuildContext context, {
  required WidgetBuilder builder,
}) {
  final navigator = Navigator.of(context, rootNavigator: true);
  final themes = InheritedTheme.capture(from: context, to: navigator.context);
  final background = Theme.of(context).colorScheme.surfaceContainerLow;
  final barrierLabel = MaterialLocalizations.of(context)
      .modalBarrierDismissLabel;
  return navigator.push<T>(
    isWideWindow(context)
        ? _DialogWindowRoute<T>(
            context: context,
            themes: themes,
            builder: (context) => Dialog(
              backgroundColor: background,
              insetPadding: const EdgeInsets.all(40),
              clipBehavior: Clip.antiAlias,
              child: SizedBox(width: _dialogWidth, child: builder(context)),
            ),
          )
        : _SheetWindowRoute<T>(
            capturedThemes: themes,
            barrierLabel: barrierLabel,
            backgroundColor: background,
            builder: (context) => Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.viewInsetsOf(context).bottom,
              ),
              child: PullToClose(child: builder(context)),
            ),
          ),
  );
}

class _SheetWindowRoute<T> extends ModalBottomSheetRoute<T> {
  _SheetWindowRoute({
    required super.builder,
    super.capturedThemes,
    super.barrierLabel,
    super.backgroundColor,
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

bool _isSheet(BuildContext context) =>
    ModalRoute.of(context) is ModalBottomSheetRoute;

class WindowFrame extends StatelessWidget {
  const WindowFrame({
    super.key,
    required this.title,
    required this.body,
    required this.bottom,
    this.leading,
    this.onBack,
    this.scrollsBody = true,
    this.minHeight = _minLayoutHeight,
  });

  final String title;
  final Widget? leading;
  final VoidCallback? onBack;
  final Widget body;
  final Widget bottom;
  final bool scrollsBody;

  /// With less height than this the fixed parts scroll along with the body.
  final double minHeight;

  @override
  Widget build(BuildContext context) {
    final isSheet = _isSheet(context);
    final theme = Theme.of(context);
    final buttonText = WidgetStatePropertyAll(
      theme.textTheme.labelLarge?.copyWith(
        fontSize: 15,
        fontWeight: FontWeight.w800,
      ),
    );
    const buttonSize = WidgetStatePropertyAll(Size(64, _buttonHeight));
    final buttons = ButtonStyle(minimumSize: buttonSize, textStyle: buttonText);
    return Theme(
      data: theme.copyWith(
        filledButtonTheme: FilledButtonThemeData(style: buttons),
        textButtonTheme: TextButtonThemeData(
          style: buttons.merge(theme.textButtonTheme.style),
        ),
      ),
      child: _ScrollsWhenCramped(minHeight: minHeight, child: _layout(isSheet)),
    );
  }

  Widget _layout(bool isSheet) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (isSheet) const _DragHandle() else const SizedBox(height: 16),
        _WindowHeader(
          title: title,
          leading: leading,
          onBack: onBack,
          hasClose: !isSheet,
        ),
        Flexible(
          child: scrollsBody
              ? _ScrollingBody(isSheet: isSheet, child: body)
              : body,
        ),
        SafeArea(
          top: false,
          minimum: EdgeInsets.only(bottom: isSheet ? 16 : 24),
          child: bottom,
        ),
      ],
    );
  }
}

class _ScrollsWhenCramped extends StatelessWidget {
  const _ScrollsWhenCramped({required this.minHeight, required this.child});

  final double minHeight;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        physics: const ClampingScrollPhysics(),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: math.max(constraints.maxHeight, minHeight),
          ),
          child: child,
        ),
      ),
    );
  }
}

/// Fades the lower edge while there is more to scroll to.
class _ScrollingBody extends StatefulWidget {
  const _ScrollingBody({required this.isSheet, required this.child});

  final bool isSheet;
  final Widget child;

  @override
  State<_ScrollingBody> createState() => _ScrollingBodyState();
}

class _ScrollingBodyState extends State<_ScrollingBody> {
  final _controller = ScrollController();
  bool _hasMore = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool _track(ScrollMetrics metrics) {
    final hasMore = metrics.extentAfter > 0;
    if (metrics.axis == Axis.vertical && hasMore != _hasMore) {
      setState(() => _hasMore = hasMore);
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final background = Theme.of(context).colorScheme.surfaceContainerLow;
    return NotificationListener<ScrollMetricsNotification>(
      onNotification: (notification) => _track(notification.metrics),
      child: NotificationListener<ScrollUpdateNotification>(
        onNotification: (notification) => _track(notification.metrics),
        child: Stack(
          children: [
            ScrollConfiguration(
              behavior: ScrollConfiguration.of(context)
                  .copyWith(scrollbars: false),
              child: RawScrollbar(
                controller: _controller,
                thumbVisibility: true,
                thickness: 4,
                radius: const Radius.circular(2),
                crossAxisMargin: 8,
                thumbColor: Theme.of(context).colorScheme.outline,
                child: SingleChildScrollView(
                  controller: _controller,
                  physics: widget.isSheet
                      ? const ClampingScrollPhysics()
                      : null,
                  child: widget.child,
                ),
              ),
            ),
            if (_hasMore)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: _fadeHeight,
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [background.withValues(alpha: 0), background],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _DragHandle extends StatelessWidget {
  const _DragHandle();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        width: 32,
        height: 4,
        decoration: BoxDecoration(
          color: Theme.of(context).bottomSheetTheme.dragHandleColor,
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }
}

/// The title is centered, unless something leads it.
class _WindowHeader extends StatelessWidget {
  const _WindowHeader({
    required this.title,
    required this.leading,
    required this.onBack,
    required this.hasClose,
  });

  final String title;
  final Widget? leading;
  final VoidCallback? onBack;
  final bool hasClose;

  @override
  Widget build(BuildContext context) {
    final label = Text(
      title,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: Theme.of(context).textTheme.titleLarge
          ?.copyWith(fontSize: 20, fontWeight: FontWeight.w800),
    );
    final close = hasClose
        ? IconButton(
            tooltip: 'Close',
            icon: const Icon(Icons.close),
            onPressed: () => Navigator.pop(context),
          )
        : null;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: _headerHeight),
      child: Padding(
        padding: EdgeInsets.fromLTRB(leading == null ? 16 : 24, 0, 16, 0),
        child: leading == null
            ? Row(
                children: [
                  SizedBox(
                    width: _headerHeight,
                    child: onBack == null
                        ? null
                        : IconButton(
                            tooltip: 'Back',
                            icon: const Icon(
                              Icons.arrow_back_ios_new,
                              size: 20,
                            ),
                            onPressed: onBack,
                          ),
                  ),
                  Expanded(child: Center(child: label)),
                  SizedBox(width: _headerHeight, child: close),
                ],
              )
            : Row(
                children: [
                  leading!,
                  const SizedBox(width: 12),
                  Expanded(child: label),
                  ?close,
                ],
              ),
      ),
    );
  }
}
