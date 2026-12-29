import 'dart:ui';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../domain/models/category.dart';
import '../../core/window_width.dart';
import '../view_models/words_bloc.dart';

class CategoryChips extends StatelessWidget {
  const CategoryChips({
    super.key,
    required this.tags,
    required this.chosen,
    required this.matchEvery,
  });

  final List<Category> tags;
  final List<Category> chosen;
  final bool matchEvery;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<WordsBloc>();
    final side = isWideWindow(context) ? 32.0 : 16.0;
    final canChooseMode = chosen.length > 1;
    return Row(
      children: [
        Expanded(
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: ScrollConfiguration(
              behavior: ScrollConfiguration.of(context).copyWith(
                dragDevices: PointerDeviceKind.values.toSet(),
                scrollbars: false,
              ),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: EdgeInsetsDirectional.only(
                  start: side,
                  end: canChooseMode ? 8 : side,
                  top: 4,
                  bottom: 4,
                ),
                child: Row(
                  spacing: 8,
                  children: [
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
                  ],
                ),
              ),
            ),
          ),
        ),
        if (canChooseMode)
          Padding(
            padding: EdgeInsetsDirectional.only(end: side),
            child: _MatchModeSwitch(matchEvery: matchEvery),
          ),
      ],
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
      style: const ButtonStyle(visualDensity: VisualDensity.compact),
      segments: const [
        ButtonSegment(
          value: false,
          icon: Icon(Icons.join_full),
          tooltip: 'Words in any chosen category',
        ),
        ButtonSegment(
          value: true,
          icon: Icon(Icons.join_inner),
          tooltip: 'Words in every chosen category',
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
