import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../data/repositories/word_repository.dart';
import '../../../domain/models/language.dart';
import '../../../domain/models/language_profile.dart';
import '../../core/adaptive_modal.dart';
import '../../core/language_flag.dart';
import '../../core/theme.dart';
import '../../core/window_width.dart';
import '../view_models/languages_bloc.dart';
import '../view_models/word_counts_bloc.dart';
import 'my_languages_screen.dart';

const _manageLabel = 'Manage languages';

class LanguageSwitcher extends StatelessWidget {
  const LanguageSwitcher({super.key});

  @override
  Widget build(BuildContext context) {
    final selection = context.watch<LanguagesBloc>().state.selection!;
    return BlocProvider(
      key: ValueKey(selection.studied.join()),
      create: (context) =>
          WordCountsBloc(context.read<WordRepository>())
            ..add(WordCountsRequested(selection.studied.toList())),
      child: _Switcher(
        studied: selection.studied.toList(),
        active: selection.active!,
      ),
    );
  }
}

class _Switcher extends StatelessWidget {
  const _Switcher({required this.studied, required this.active});

  static const _menuWidth = 320.0;

  final List<Language> studied;
  final Language active;

  void _activate(BuildContext context, Language language) {
    if (language == active) return;
    context.read<LanguagesBloc>().add(LanguageActivated(language));
  }

  void _manage(BuildContext context) =>
      Navigator.push(context, MyLanguagesScreen.route());

  Future<void> _openSheet(BuildContext context) async {
    final counts = context.read<WordCountsBloc>();
    final picked = await showAdaptiveModal<Language>(
      context,
      showDragHandle: true,
<<<<<<< HEAD
      builder: (_) => BlocProvider.value(
=======
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.windowSurface,
      builder: (sheetContext) => BlocProvider.value(
>>>>>>> 573258f (Move language switching out of the drawer)
        value: counts,
        child: _LanguageSheet(
          studied: studied,
          active: active,
          onManage: () {
            Navigator.pop(sheetContext);
            _manage(context);
          },
        ),
      ),
    );
    if (picked != null && context.mounted) _activate(context, picked);
  }

  @override
  Widget build(BuildContext context) {
    if (!isWideWindow(context)) {
      return _Title(active: active, onTap: () => _openSheet(context));
    }
    return MenuAnchor(
      style: MenuStyle(
        backgroundColor: WidgetStatePropertyAll(
          Theme.of(context).colorScheme.surfaceContainerLow,
        ),
        padding: const WidgetStatePropertyAll(EdgeInsets.all(8)),
      ),
      menuChildren: [
        for (final language in studied)
          SizedBox(
            width: _menuWidth,
            child: _LanguageTile(
              language: language,
              isActive: language == active,
              onTap: () => _activate(context, language),
              closesMenu: true,
            ),
          ),
        SizedBox(
          width: _menuWidth,
          child: Align(
            alignment: Alignment.centerRight,
            // Not a menu item, so it closes the menu itself.
            child: Builder(
              builder: (menuContext) => TextButton(
                style: TextButton.styleFrom(
                  textStyle: Theme.of(context).textTheme.labelMedium,
                  minimumSize: Size.zero,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 6,
                  ),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                onPressed: () {
                  MenuController.maybeOf(menuContext)?.close();
                  _manage(context);
                },
                child: const Text(_manageLabel),
              ),
            ),
          ),
        ),
      ],
      builder: (context, controller, _) => _Title(
        active: active,
        onTap: () => controller.isOpen ? controller.close() : controller.open(),
      ),
    );
  }
}

class _Title extends StatelessWidget {
  const _Title({required this.active, required this.onTap});

  final Language active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Tooltip(
      message: 'Change language',
      child: InkWell(
        borderRadius: fieldRadius,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 8,
            children: [
              LanguageFlag(active, width: 28),
              Flexible(
                child: Text(
                  profileFor(active).endonym,
                  overflow: TextOverflow.ellipsis,
                  style: theme.switcherTitleStyle,
                ),
              ),
              const Icon(Icons.keyboard_arrow_down),
            ],
          ),
        ),
      ),
    );
  }
}

class _LanguageSheet extends StatelessWidget {
  const _LanguageSheet({
    required this.studied,
    required this.active,
    required this.onManage,
  });

  final List<Language> studied;
  final Language active;
  final VoidCallback onManage;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 4,
          children: [
            Padding(
<<<<<<< HEAD
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Text('Language', style: Theme.of(context).panelTitleStyle),
=======
              padding: const EdgeInsets.fromLTRB(16, 0, 0, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Language',
                      style: Theme.of(context).textTheme.titleLarge
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                  ),
                  TextButton(
                    onPressed: onManage,
                    child: const Text(_manageLabel),
                  ),
                ],
              ),
>>>>>>> 573258f (Move language switching out of the drawer)
            ),
            for (final language in studied)
              _LanguageTile(
                language: language,
                isActive: language == active,
                onTap: () => Navigator.pop(context, language),
              ),
          ],
        ),
      ),
    );
  }
}

class _LanguageTile extends StatelessWidget {
  const _LanguageTile({
    required this.language,
    required this.isActive,
    required this.onTap,
    this.closesMenu = false,
  });

  final Language language;
  final bool isActive;
  final VoidCallback onTap;
  final bool closesMenu;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final count = context.select<WordCountsBloc, int?>(
      (counts) => counts.state[language],
    );
    final content = Row(
      spacing: 16,
      children: [
        LanguageFlag(language, width: 28),
        Expanded(
          child: Text(
            profileFor(language).endonym,
            style: theme.strongStyle?.copyWith(color: colors.onSurface),
          ),
        ),
        if (count != null)
          Text(
            count == 1 ? '1 word' : '$count words',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
        SizedBox(
          width: 24,
          child: isActive ? Icon(Icons.check, color: colors.accentText) : null,
        ),
      ],
    );
    final style = ButtonStyle(
      backgroundColor: WidgetStatePropertyAll(
        isActive ? colors.surfaceContainerHigh : Colors.transparent,
      ),
      minimumSize: const WidgetStatePropertyAll(Size.fromHeight(56)),
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: 16),
      ),
      shape: WidgetStatePropertyAll(
        RoundedRectangleBorder(borderRadius: cardRadius),
      ),
    );
    return closesMenu
        ? MenuItemButton(style: style, onPressed: onTap, child: content)
        : TextButton(style: style, onPressed: onTap, child: content);
  }
}
