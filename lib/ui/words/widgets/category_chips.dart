import 'dart:ui';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../domain/models/category.dart';
import '../../core/window_width.dart';
import '../view_models/words_bloc.dart';

class CategoryChips extends StatelessWidget {
  const CategoryChips({
    super.key,
    required this.categories,
    required this.chosen,
  });

  final List<Category> categories;
  final List<Category> chosen;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<WordsBloc>();
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: ScrollConfiguration(
        behavior: ScrollConfiguration.of(context).copyWith(
          dragDevices: PointerDeviceKind.values.toSet(),
          scrollbars: false,
        ),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: EdgeInsets.symmetric(
            horizontal: isWideWindow(context) ? 32 : 16,
            vertical: 4,
          ),
          child: Row(
            spacing: 8,
            children: [
              _Chip(
                label: 'All',
                isSelected: chosen.isEmpty,
                onTap: () => bloc.add(const WordsFilterCleared()),
              ),
              for (final category in categories)
                _Chip(
                  label: category.name,
                  isSelected: chosen.contains(category),
                  onTap: () => bloc.add(WordsFilterToggled(category.id)),
                ),
            ],
          ),
        ),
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
