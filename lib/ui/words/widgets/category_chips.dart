import 'dart:ui';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../domain/models/category.dart';
import '../../core/theme.dart';
import '../../core/window_width.dart';
import '../view_models/words_bloc.dart';

class CategoryChips extends StatelessWidget {
  const CategoryChips({
    super.key,
    required this.tags,
    required this.chosen,
    required this.matchEvery,
    required this.onOpenCategories,
  });

  final List<Category> tags;
  final List<Category> chosen;
  final bool matchEvery;
  final VoidCallback onOpenCategories;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<WordsBloc>();
    final isWide = isWideWindow(context);
    final side = isWide ? 32.0 : 16.0;
    final canChooseMode = chosen.length > 1;
    final mode = _MatchModeSwitch(matchEvery: matchEvery);
    final isModeInRow = isWide && canChooseMode;
    final chips = <Widget>[
      _Chip(
        label: 'All',
        isSelected: chosen.isEmpty,
        onTap: () => bloc.add(const WordsAllShown()),
      ),
      for (final category in tags)
        _Chip(
          label: category.label,
          isSelected: chosen.contains(category),
          onTap: () => bloc.add(WordsFilterToggled(category.id)),
        ),
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 8,
        children: [
          Padding(
            padding: EdgeInsetsDirectional.only(
              start: side,
              end: isModeInRow ? side : 0,
            ),
            child: _ChipStrip(
              endGap: isModeInRow ? 0 : side,
              leading: _CategoriesButton(
                count: tags.length,
                onPressed: onOpenCategories,
              ),
              trailing: isModeInRow ? mode : null,
              children: chips,
            ),
          ),
          if (!isWide && canChooseMode)
            Padding(
              padding: EdgeInsets.symmetric(horizontal: side),
              child: Align(
                alignment: AlignmentDirectional.centerEnd,
                child: mode,
              ),
            ),
        ],
      ),
    );
  }
}

class _ChipStrip extends StatefulWidget {
  const _ChipStrip({
    required this.children,
    required this.leading,
    required this.endGap,
    this.trailing,
  });

  final List<Widget> children;
  final Widget leading;
  final Widget? trailing;
  final double endGap;

  @override
  State<_ChipStrip> createState() => _ChipStripState();
}

class _ChipStripState extends State<_ChipStrip> {
  static const _gap = 8.0;

  final _leadingKey = GlobalKey();
  final _trailingKey = GlobalKey();
  double _leadingWidth = 0;
  double _trailingWidth = 0;

  void _measureOverlays() {
    if (!mounted) return;
    final leading = _leadingKey.currentContext?.size?.width ?? 0;
    final trailing = _trailingKey.currentContext?.size?.width ?? 0;
    if (leading == _leadingWidth && trailing == _trailingWidth) return;
    setState(() {
      _leadingWidth = leading;
      _trailingWidth = trailing;
    });
  }

  Widget _overlay(AlignmentDirectional alignment, Key key, Widget child) =>
      Align(
        alignment: alignment,
        heightFactor: 1,
        child: KeyedSubtree(key: key, child: child),
      );

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) => _measureOverlays());
    final trailing = widget.trailing;
    return Stack(
      alignment: Alignment.center,
      children: [
        SizedBox(
          width: double.infinity,
          child: ScrollConfiguration(
            behavior: ScrollConfiguration.of(context).copyWith(
              dragDevices: PointerDeviceKind.values.toSet(),
              scrollbars: false,
            ),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsetsDirectional.only(
                start: _leadingWidth + _gap,
                end: trailing == null ? widget.endGap : _trailingWidth + _gap,
              ),
              child: Row(spacing: _gap, children: widget.children),
            ),
          ),
        ),
        _overlay(AlignmentDirectional.centerStart, _leadingKey, widget.leading),
        if (trailing != null)
          _overlay(AlignmentDirectional.centerEnd, _trailingKey, trailing),
      ],
    );
  }
}

class _CategoriesButton extends StatelessWidget {
  const _CategoriesButton({required this.count, required this.onPressed});

  static const _iconSize = 20.0;
  static const _sidePadding = 10.0;

  final int count;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Badge(
      isLabelVisible: count > 0,
      label: Text('$count'),
      backgroundColor: colors.primary,
      textColor: colors.onPrimary,
      child: ActionChip(
        tooltip: 'Categories',
        label: Icon(
          Icons.new_label_outlined,
          size: _iconSize,
          color: colors.accentText,
        ),
        onPressed: onPressed,
        color: WidgetStatePropertyAll(colors.surfaceContainerHigh),
        padding: EdgeInsets.zero,
        labelPadding: const EdgeInsets.symmetric(horizontal: _sidePadding),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        side: BorderSide(color: colors.surfaceContainerHigh),
      ),
    );
  }
}

class _MatchModeSwitch extends StatelessWidget {
  const _MatchModeSwitch({required this.matchEvery});

  final bool matchEvery;

  @override
  Widget build(BuildContext context) {
    return SegmentedButton<bool>(
      showSelectedIcon: false,
      style: SegmentedButton.styleFrom(
        visualDensity: VisualDensity.compact,
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        selectedBackgroundColor: Theme.of(context)
            .colorScheme
            .secondaryContainer,
      ),
      segments: const [
        ButtonSegment(
          value: false,
          icon: Icon(Icons.join_full),
          label: Text('Any tag'),
        ),
        ButtonSegment(
          value: true,
          icon: Icon(Icons.join_inner),
          label: Text('Every tag'),
        ),
      ],
      selected: {matchEvery},
      onSelectionChanged: (selected) => context.read<WordsBloc>().add(
        WordsMatchModeChanged(matchEvery: selected.single),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => onTap(),
      showCheckmark: false,
      color: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? colors.primary
            : colors.surface,
      ),
      labelStyle: Theme.of(context).textTheme.labelLarge?.copyWith(
        color: isSelected ? colors.onPrimary : colors.onSurface,
        fontWeight: FontWeight.w700,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      side: BorderSide(color: isSelected ? colors.primary : colors.outline),
    );
  }
}
