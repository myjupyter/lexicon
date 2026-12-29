import 'package:material_ui/material_ui.dart';

const _pullToCloseDistance = 64.0;

class PullToClose extends StatefulWidget {
  const PullToClose({super.key, required this.child});

  final Widget child;

  @override
  State<PullToClose> createState() => _PullToCloseState();
}

class _PullToCloseState extends State<PullToClose> {
  double _pulled = 0;

  bool _onScroll(ScrollNotification notification) {
    if (notification.metrics.axis != Axis.vertical) return false;
    switch (notification) {
      case ScrollStartNotification():
        _pulled = 0;
      case OverscrollNotification(:final overscroll, dragDetails: _?):
        _pulled -= overscroll;
      case ScrollEndNotification() when _pulled > _pullToCloseDistance:
        _pulled = 0;
        Navigator.pop(context);
      default:
    }
    return false;
  }

  @override
  Widget build(BuildContext context) =>
      NotificationListener<ScrollNotification>(
        onNotification: _onScroll,
        child: widget.child,
      );
}
