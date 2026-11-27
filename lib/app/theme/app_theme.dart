import 'package:expense_tracker/app/theme/app_palette.dart';
import 'package:expense_tracker/app/theme/app_tokens.dart';
import 'package:expense_tracker/app/theme/app_typography.dart';
import 'package:material_ui/material_ui.dart';

/// Light and dark themes built from docs/design/DESIGN.md.
abstract final class AppTheme {
  static final ThemeData light = _build(_lightScheme, AppPalette.light);
  static final ThemeData dark = _build(_darkScheme, AppPalette.dark);

  // Brand roles from the design file. Neutral surfaces follow the design's
  // "Neutral Foundations" (slate) rather than the generated lavender tones.
  static const _lightScheme = ColorScheme(
    brightness: Brightness.light,
    primary: Color(0xFF1937FE),
    onPrimary: Colors.white,
    primaryContainer: Color(0xFFDFE0FF),
    onPrimaryContainer: Color(0xFF000A63),
    secondary: Color(0xFF841CD8),
    onSecondary: Colors.white,
    secondaryContainer: Color(0xFFF0DBFF),
    onSecondaryContainer: Color(0xFF2C0050),
    tertiary: Color(0xFF006560),
    onTertiary: Colors.white,
    tertiaryContainer: Color(0xFF3DFBF1),
    onTertiaryContainer: Color(0xFF00201E),
    error: Color(0xFFBA1A1A),
    onError: Colors.white,
    errorContainer: Color(0xFFFFDAD6),
    onErrorContainer: Color(0xFF93000A),
    surface: Color(0xFFF8FAFC),
    onSurface: Color(0xFF0F172A),
    onSurfaceVariant: Color(0xFF64748B),
    surfaceContainerLowest: Colors.white,
    surfaceContainerLow: Colors.white,
    surfaceContainer: Color(0xFFF1F5F9),
    surfaceContainerHigh: Color(0xFFE2E8F0),
    surfaceContainerHighest: Color(0xFFCBD5E1),
    outline: Color(0xFF94A3B8),
    outlineVariant: Color(0xFFE2E8F0),
    inverseSurface: Color(0xFF283044),
    onInverseSurface: Color(0xFFEEF0FF),
    inversePrimary: Color(0xFFBCC2FF),
    shadow: Colors.black,
    scrim: Colors.black,
    surfaceTint: Colors.transparent,
  );

  static const _darkScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: Color(0xFFBCC2FF),
    onPrimary: Color(0xFF000A63),
    primaryContainer: Color(0xFF0023D9),
    onPrimaryContainer: Color(0xFFDFE0FF),
    secondary: Color(0xFFDDB7FF),
    onSecondary: Color(0xFF2C0050),
    secondaryContainer: Color(0xFF6900B3),
    onSecondaryContainer: Color(0xFFF0DBFF),
    tertiary: Color(0xFF00DDD4),
    onTertiary: Color(0xFF00201E),
    tertiaryContainer: Color(0xFF00504C),
    onTertiaryContainer: Color(0xFF3DFBF1),
    error: Color(0xFFFFB4AB),
    onError: Color(0xFF690005),
    errorContainer: Color(0xFF93000A),
    onErrorContainer: Color(0xFFFFDAD6),
    surface: Color(0xFF0B1120),
    onSurface: Color(0xFFF8FAFC),
    onSurfaceVariant: Color(0xFF94A3B8),
    surfaceContainerLowest: Color(0xFF0B1120),
    surfaceContainerLow: Color(0xFF0F172A),
    surfaceContainer: Color(0xFF1E293B),
    surfaceContainerHigh: Color(0xFF334155),
    surfaceContainerHighest: Color(0xFF475569),
    outline: Color(0xFF64748B),
    outlineVariant: Color(0xFF334155),
    inverseSurface: Color(0xFFF8FAFC),
    onInverseSurface: Color(0xFF0F172A),
    inversePrimary: Color(0xFF1937FE),
    shadow: Colors.black,
    scrim: Colors.black,
    surfaceTint: Colors.transparent,
  );

  static ThemeData _build(ColorScheme colors, AppPalette palette) {
    final isDark = colors.brightness == Brightness.dark;
    final textTheme = AppTypography.textTheme(colors);
    const stadium = StadiumBorder();

    return ThemeData(
      useMaterial3: true,
      colorScheme: colors,
      fontFamily: AppTypography.fontFamily,
      textTheme: textTheme,
      scaffoldBackgroundColor: colors.surface,
      extensions: [palette],
      appBarTheme: AppBarTheme(
        backgroundColor: colors.surface,
        foregroundColor: colors.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.headlineMedium,
      ),
      cardTheme: CardThemeData(
        color: colors.surfaceContainerLow,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.control),
          side: BorderSide(color: palette.cardBorder),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 56),
          shape: stadium,
          textStyle: textTheme.titleMedium,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, 48),
          shape: stadium,
          side: BorderSide(color: colors.outlineVariant),
          textStyle: textTheme.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(48, 48),
          shape: stadium,
          textStyle: textTheme.labelLarge,
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          minimumSize: const Size(48, 48),
          shape: stadium,
          side: BorderSide(color: colors.outlineVariant),
          selectedBackgroundColor: colors.primaryContainer,
          selectedForegroundColor: colors.onPrimaryContainer,
          textStyle: textTheme.labelLarge,
        ),
      ),
      chipTheme: ChipThemeData(
        shape: stadium,
        side: BorderSide.none,
        backgroundColor: colors.surfaceContainer,
        selectedColor: colors.primaryContainer,
        checkmarkColor: colors.onPrimaryContainer,
        labelStyle: textTheme.labelLarge,
        secondaryLabelStyle: textTheme.labelLarge?.copyWith(
          color: colors.onPrimaryContainer,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: colors.surfaceContainer,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 24,
          vertical: 18,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.control),
          borderSide: isDark
              ? BorderSide(color: colors.outlineVariant)
              : BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.control),
          borderSide: isDark
              ? BorderSide(color: colors.outlineVariant)
              : BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.control),
          borderSide: BorderSide(
            color: isDark ? palette.keyFigure : colors.primary,
            width: 2,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.control),
          borderSide: BorderSide(color: colors.error),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: isDark
            ? colors.surfaceContainer
            : colors.surfaceContainerLowest,
        modalBackgroundColor: isDark
            ? colors.surfaceContainer
            : colors.surfaceContainerLowest,
        showDragHandle: true,
        dragHandleColor: isDark
            ? const Color(0xFF475569)
            : const Color(0xFFCBD5E1),
        dragHandleSize: const Size(44, 5),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppRadius.sheet),
          ),
        ),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: colors.surface,
        indicatorColor: colors.primaryContainer,
        selectedIconTheme: IconThemeData(color: colors.onPrimaryContainer),
        unselectedIconTheme: IconThemeData(color: colors.onSurfaceVariant),
        selectedLabelTextStyle: textTheme.labelMedium?.copyWith(
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelTextStyle: textTheme.labelMedium?.copyWith(
          color: colors.onSurfaceVariant,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: colors.outlineVariant,
        thickness: 1,
        space: 1,
      ),
    );
  }
}
