import 'package:material_ui/material_ui.dart';

import 'package:lexicon/domain/models/language_level.dart';
import 'package:lexicon/ui/core/drag_to_scroll.dart';

class LevelPicker extends StatefulWidget {
  const LevelPicker({super.key, required this.level, required this.onChanged});

  final LanguageLevel? level;
  final ValueChanged<LanguageLevel?> onChanged;

  @override
  State<LevelPicker> createState() => _LevelPickerState();
}

class _LevelPickerState extends State<LevelPicker> {
  static const _items = <LanguageLevel?>[null, ...LanguageLevel.values];
  static const _itemExtent = 40.0;
  static const _visibleItems = 5;
  static const _snapDuration = Duration(milliseconds: 250);

  late int _index = _items.indexOf(widget.level);
  late LanguageLevel? _saved = widget.level;
  late final _wheel = FixedExtentScrollController(initialItem: _index);

  String _label(LanguageLevel? level) => level?.label ?? 'Not set';

  String _description(LanguageLevel? level) => switch (level) {
    null => 'Choose the level that fits you best.',
    LanguageLevel.a1 => 'You understand and use very simple phrases.',
    LanguageLevel.a1Plus =>
      'You can ask and answer simple questions about yourself.',
    LanguageLevel.a2 => 'You manage short exchanges on familiar topics.',
    LanguageLevel.a2Plus =>
      'You can keep a simple conversation going and describe your day.',
    LanguageLevel.b1 => 'You handle everyday situations and simple texts.',
    LanguageLevel.b1Plus =>
      'You can explain your opinions and cope with less predictable '
          'situations.',
    LanguageLevel.b2 => 'You talk with ease and follow complex texts.',
    LanguageLevel.b2Plus =>
      'You argue a point in detail and rarely search for words.',
    LanguageLevel.c1 => 'You express yourself fluently and precisely.',
    LanguageLevel.c1Plus =>
      'You handle demanding texts and subtle meanings with little effort.',
    LanguageLevel.c2 =>
      'You understand practically everything you hear or read.',
  };

  bool _save(ScrollEndNotification notification) {
    final level = _items[_index];
    if (level != _saved) {
      _saved = level;
      widget.onChanged(level);
    }
    return false;
  }

  void _scrollTo(int index) => _wheel.animateToItem(
    index,
    duration: _snapDuration,
    curve: Curves.easeOut,
  );

  @override
  void dispose() {
    _wheel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Column(
      spacing: 12,
      children: [
        SizedBox(
          height: _itemExtent * _visibleItems,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                height: _itemExtent,
                decoration: ShapeDecoration(
                  shape: const StadiumBorder(),
                  color: colors.secondaryContainer,
                ),
              ),
              NotificationListener<ScrollNotification>(
                onNotification: (_) => true,
                child: NotificationListener<ScrollEndNotification>(
                  onNotification: _save,
                  child: DragToScroll(
                    child: ListWheelScrollView(
                      controller: _wheel,
                      itemExtent: _itemExtent,
                      physics: const FixedExtentScrollPhysics(),
                      overAndUnderCenterOpacity: 0.4,
                      onSelectedItemChanged: (index) =>
                          setState(() => _index = index),
                      children: [
                        for (final (index, level) in _items.indexed)
                          Semantics(
                            button: true,
                            selected: index == _index,
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () => _scrollTo(index),
                              child: Center(
                                child: Text(
                                  _label(level),
                                  style: theme.textTheme.titleLarge,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        IndexedStack(
          index: _index,
          alignment: Alignment.topCenter,
          children: [
            for (final level in _items)
              Text(_description(level), textAlign: TextAlign.center),
          ],
        ),
      ],
    );
  }
}
