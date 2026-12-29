import 'package:material_ui/material_ui.dart';

/// The logo without a background.
class LexiconSymbol extends StatelessWidget {
  const LexiconSymbol({super.key, required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/images/lexicon_symbol.png',
      width: size,
      height: size,
      excludeFromSemantics: true,
    );
  }
}

/// The symbol with the app name next to it.
class LexiconLogo extends StatelessWidget {
  const LexiconLogo({super.key, this.size = 40});

  final double size;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: size / 4,
      children: [
        LexiconSymbol(size: size),
        Text(
          'lexicon',
          style: theme.textTheme.headlineSmall?.copyWith(
            fontSize: size * 0.7,
            fontWeight: FontWeight.w800,
            // Navy in the light theme.
            color: theme.colorScheme.onSurface,
          ),
        ),
      ],
    );
  }
}
