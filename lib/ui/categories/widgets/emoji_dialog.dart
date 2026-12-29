import 'dart:math';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../domain/models/emoji_catalog.dart';
import '../../core/search_field.dart';
import '../../core/theme.dart';
import '../view_models/emoji_list_bloc.dart';
import 'emoji_tile.dart';

typedef EmojiPick = ({String? emoji});

class EmojiDialog extends StatefulWidget {
  const EmojiDialog({super.key, this.selected});

  final String? selected;

  static Future<EmojiPick?> show(BuildContext context, {String? selected}) {
    final catalog = context.read<EmojiCatalog>();
    return showDialog<EmojiPick>(
      context: context,
      builder: (_) => BlocProvider(
        create: (_) => EmojiListBloc(catalog)..add(const EmojiListRequested()),
        child: EmojiDialog(selected: selected),
      ),
    );
  }

  @override
  State<EmojiDialog> createState() => _EmojiDialogState();
}

class _EmojiDialogState extends State<EmojiDialog> {
  static const _width = 342.0;
  static const _height = 560.0;

  final _query = TextEditingController();

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  void _pick(String? emoji) =>
      Navigator.pop<EmojiPick>(context, (emoji: emoji));

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Dialog(
      backgroundColor: theme.colorScheme.windowSurface,
      insetPadding: const EdgeInsets.all(24),
      child: SizedBox(
        width: _width,
        height: min(_height, MediaQuery.sizeOf(context).height),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 16,
            children: [
              Text(
                'Choose emoji',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              SearchField(
                controller: _query,
                hint: 'Search emoji',
                height: 48,
                onChanged: (query) => context.read<EmojiListBloc>().add(
                  EmojiListQueryChanged(query),
                ),
              ),
              Expanded(
                child: BlocBuilder<EmojiListBloc, List<String>?>(
                  builder: (context, glyphs) => switch (glyphs) {
                    null => const Center(child: CircularProgressIndicator()),
                    [] => const Center(child: Text('No emoji found')),
                    _ => GridView.builder(
                      gridDelegate:
                          const SliverGridDelegateWithMaxCrossAxisExtent(
                            maxCrossAxisExtent: EmojiTile.size,
                            mainAxisSpacing: 8,
                            crossAxisSpacing: 8,
                          ),
                      itemCount: glyphs.length,
                      itemBuilder: (context, index) => EmojiTile.glyph(
                        glyphs[index],
                        isSelected: glyphs[index] == widget.selected,
                        onTap: () => _pick(glyphs[index]),
                      ),
                    ),
                  },
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton(
                    onPressed: () => _pick(null),
                    child: const Text('No emoji'),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cancel'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
