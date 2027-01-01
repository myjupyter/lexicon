import 'package:material_ui/material_ui.dart';

const fontFamily = 'Nunito';

abstract final class BrandColors {
  static const primary = Color(0xFF2A5BE8);
  static const primaryLight = Color(0xFFA8C6FF);
  static const navy = Color(0xFF16245C);
  static const white = Color(0xFFFFFFFF);
  static const textSecondary = Color(0xFF4A5785);
  static const surfaceBlue = Color(0xFFEAF1FF);
  static const surface = Color(0xFFF6F8FD);
  static const outline = Color(0xFFBFC4D6);
  static const error = Color(0xFFBA1A1A);
  static const onError = Color(0xFFFFFFFF);
  static const searchHighlight = Color(0xFFFFE58A);
}

abstract final class DarkBrandColors {
  static const accentText = Color(0xFF7EA2FF);
  static const textPrimary = Color(0xFFF6F8FD);
  static const textSecondary = Color(0xFFA9B4D8);
  static const background = Color(0xFF0E1430);
  static const surface = Color(0xFF171F45);
  static const surfaceBlue = Color(0xFF202A57);
  static const outline = Color(0xFF3A4573);
  static const error = Color(0xFFFFB4AB);
  static const onError = Color(0xFF410002);
  static const searchHighlight = Color(0xFF6B5A00);
  static const markedWord = Color(0xFF334893);
}

extension AccentText on ColorScheme {
  /// [primary] for text and icons: on the dark background it is too dim.
  Color get accentText =>
      brightness == Brightness.dark ? DarkBrandColors.accentText : primary;
}

extension MarkedWord on ColorScheme {
  Color get markedWord => brightness == Brightness.dark
      ? DarkBrandColors.markedWord
      : BrandColors.primaryLight;

  Color get onMarkedWord => brightness == Brightness.dark
      ? DarkBrandColors.textPrimary
      : BrandColors.navy;
}

extension ScoreColors on ColorScheme {
  Color get scoreLow => brightness == Brightness.dark
      ? const Color(0xFFFF8A80)
      : const Color(0xFFD32F2F);

  Color get scoreMiddle => brightness == Brightness.dark
      ? const Color(0xFFFFCA45)
      : const Color(0xFFE0A100);

  Color get scoreHigh => brightness == Brightness.dark
      ? const Color(0xFF8BD66A)
      : const Color(0xFF5BAE36);

  Color get scoreFull => brightness == Brightness.dark
      ? const Color(0xFF2E7D32)
      : const Color(0xFF1B6B2F);
}

extension SearchHighlight on ColorScheme {
  Color get searchHighlight => brightness == Brightness.dark
      ? DarkBrandColors.searchHighlight
      : BrandColors.searchHighlight;
}

const pageToolbarHeight = 64.0;

const controlRadius = BorderRadius.all(Radius.circular(8));
const fieldRadius = BorderRadius.all(Radius.circular(12));
const cardRadius = BorderRadius.all(Radius.circular(16));

const _tabLabelStyle = TextStyle(
  fontFamily: fontFamily,
  fontSize: 14,
  fontWeight: FontWeight.w800,
);

extension HeadwordStyle on ThemeData {
  TextStyle? get headwordStyle => textTheme.headlineMedium?.copyWith(
    fontSize: 32,
    fontWeight: FontWeight.w800,
  );

  TextStyle? get sectionStyle => textTheme.titleMedium?.copyWith(
    fontSize: 18,
    fontWeight: FontWeight.w800,
  );

  TextStyle? get itemTitleStyle => textTheme.titleMedium?.copyWith(
    fontSize: 17,
    fontWeight: FontWeight.w800,
  );

  TextStyle? get panelTitleStyle =>
      textTheme.titleLarge?.copyWith(fontSize: 20, fontWeight: FontWeight.w800);

  TextStyle? get switcherTitleStyle =>
      textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800);

  TextStyle? get strongStyle =>
      textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w800);

  TextStyle? get compactStrongStyle =>
      textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w800);

  TextStyle? get tappableWordStyle =>
      textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w700);

  TextStyle? get buttonLabelStyle =>
      textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w800);

  TextStyle? get captionStyle => textTheme.labelMedium?.copyWith(
    color: colorScheme.accentText,
    fontWeight: FontWeight.w800,
  );

  TextStyle? get counterStyle => textTheme.labelLarge?.copyWith(
    color: colorScheme.onSurfaceVariant,
    fontWeight: FontWeight.w800,
  );

  TextStyle? get scoreStyle =>
      textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w800);

  TextStyle? get badgeStyle => textTheme.labelSmall?.copyWith(
    color: colorScheme.onSurfaceVariant,
    fontWeight: FontWeight.w800,
  );

  TextStyle? get tableHeaderStyle => textTheme.titleSmall?.copyWith(
    color: colorScheme.onSecondaryContainer,
    fontWeight: FontWeight.w800,
  );

  TextStyle get highlightSpanStyle =>
      TextStyle(color: colorScheme.onPrimary, fontWeight: FontWeight.w800);

  TextStyle get answerSpanStyle =>
      TextStyle(color: colorScheme.accentText, fontWeight: FontWeight.bold);
}

extension TranslationStyle on ThemeData {
  TextStyle? get translationStyle =>
      textTheme.bodyMedium?.copyWith(color: colorScheme.onSurfaceVariant);
}

ThemeData appTheme(Brightness brightness) {
  final colors = _colorScheme(brightness);
  return ThemeData(
    colorScheme: colors,
    fontFamily: fontFamily,
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: colors.primary,
      foregroundColor: colors.onPrimary,
    ),
    bottomSheetTheme: BottomSheetThemeData(dragHandleColor: colors.outline),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: colors.accentText),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(foregroundColor: colors.accentText),
    ),
    chipTheme: _chipTheme(colors),
    tabBarTheme: TabBarThemeData(
      labelColor: colors.accentText,
      unselectedLabelColor: colors.onSurfaceVariant,
      indicator: UnderlineTabIndicator(
        borderSide: BorderSide(color: colors.primary, width: 3),
      ),
      indicatorSize: TabBarIndicatorSize.tab,
      dividerColor: colors.outline,
      labelStyle: _tabLabelStyle,
      unselectedLabelStyle: _tabLabelStyle,
    ),
    appBarTheme: _appBarTheme(colors),
    actionIconTheme: ActionIconThemeData(
      backButtonIconBuilder: (_) =>
          const Icon(Icons.arrow_back_ios_new, size: 20),
    ),
    dialogTheme: _dialogTheme(colors),
    inputDecorationTheme: InputDecorationThemeData(
      border: const OutlineInputBorder(borderRadius: fieldRadius),
      focusedBorder: OutlineInputBorder(
        borderRadius: fieldRadius,
        borderSide: BorderSide(color: colors.accentText, width: 2),
      ),
      floatingLabelStyle: WidgetStateTextStyle.resolveWith(
        (states) => TextStyle(
          color: states.contains(WidgetState.error)
              ? colors.error
              : states.contains(WidgetState.focused)
              ? colors.accentText
              : colors.onSurfaceVariant,
        ),
      ),
    ),
  );
}

AppBarThemeData _appBarTheme(ColorScheme colors) => AppBarThemeData(
  toolbarHeight: pageToolbarHeight,
  centerTitle: true,
  titleTextStyle: TextStyle(
    fontFamily: fontFamily,
    fontSize: 20,
    fontWeight: FontWeight.w800,
    height: 1.27,
    color: colors.onSurface,
  ),
);

DialogThemeData _dialogTheme(ColorScheme colors) => DialogThemeData(
  backgroundColor: colors.surfaceContainerLow,
  titleTextStyle: TextStyle(
    fontFamily: fontFamily,
    fontSize: 24,
    fontWeight: FontWeight.w800,
    height: 1.33,
    color: colors.onSurface,
  ),
);

ChipThemeData _chipTheme(ColorScheme colors) {
  Color whenSelected(Set<WidgetState> states, Color selected, Color other) =>
      states.contains(WidgetState.selected) ? selected : other;
  return ChipThemeData(
    color: WidgetStateProperty.resolveWith(
      (states) => whenSelected(states, colors.primary, Colors.transparent),
    ),
    side: WidgetStateBorderSide.resolveWith(
      (states) => BorderSide(
        color: whenSelected(states, colors.primary, colors.outline),
      ),
    ),
    shape: const RoundedRectangleBorder(borderRadius: controlRadius),
    checkmarkColor: colors.onPrimary,
    labelStyle: TextStyle(
      fontFamily: fontFamily,
      fontSize: 14,
      fontWeight: FontWeight.w800,
      letterSpacing: 0.1,
      height: 1.43,
      color: WidgetStateColor.resolveWith(
        (states) => whenSelected(states, colors.onPrimary, colors.onSurface),
      ),
    ),
  );
}

ColorScheme _colorScheme(Brightness brightness) {
  final seeded = ColorScheme.fromSeed(
    seedColor: BrandColors.primary,
    brightness: brightness,
  );
  return switch (brightness) {
    Brightness.light => seeded.copyWith(
      primary: BrandColors.primary,
      onPrimary: BrandColors.white,
      primaryContainer: BrandColors.primaryLight,
      onPrimaryContainer: BrandColors.navy,
      secondaryContainer: BrandColors.surfaceBlue,
      onSecondaryContainer: BrandColors.navy,
      surface: BrandColors.white,
      onSurface: BrandColors.navy,
      onSurfaceVariant: BrandColors.textSecondary,
      surfaceContainerLowest: BrandColors.white,
      surfaceContainerLow: BrandColors.surface,
      surfaceContainer: BrandColors.surface,
      surfaceContainerHigh: BrandColors.surfaceBlue,
      surfaceContainerHighest: BrandColors.surfaceBlue,
      outline: BrandColors.outline,
      error: BrandColors.error,
      onError: BrandColors.onError,
    ),
    Brightness.dark => seeded.copyWith(
      primary: BrandColors.primary,
      onPrimary: BrandColors.white,
      primaryContainer: BrandColors.primary,
      onPrimaryContainer: BrandColors.white,
      secondaryContainer: DarkBrandColors.surfaceBlue,
      onSecondaryContainer: DarkBrandColors.textPrimary,
      surface: DarkBrandColors.background,
      onSurface: DarkBrandColors.textPrimary,
      onSurfaceVariant: DarkBrandColors.textSecondary,
      surfaceContainerLowest: DarkBrandColors.background,
      surfaceContainerLow: DarkBrandColors.surface,
      surfaceContainer: DarkBrandColors.surface,
      surfaceContainerHigh: DarkBrandColors.surfaceBlue,
      surfaceContainerHighest: DarkBrandColors.surfaceBlue,
      outline: DarkBrandColors.outline,
      error: DarkBrandColors.error,
      onError: DarkBrandColors.onError,
    ),
  };
}
