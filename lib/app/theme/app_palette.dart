import 'package:material_ui/material_ui.dart';

/// Brand colors and effects that have no slot in [ColorScheme].
///
/// Values come from docs/design/DESIGN.md. Income and expense text colors are
/// darker than the design's #10B981 / #EF4444 in light mode, because those
/// fail WCAG AA contrast on white. The design values remain available as
/// [incomeAccent] and [expenseAccent] for icons and fills.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.primaryGradient,
    required this.secondaryGradient,
    required this.glowCyan,
    required this.glowViolet,
    required this.keyFigure,
    required this.income,
    required this.incomeAccent,
    required this.incomeContainer,
    required this.expense,
    required this.expenseAccent,
    required this.expenseContainer,
    required this.warning,
    required this.cardBorder,
    required this.cardShadow,
    required this.floatingShadow,
  });

  /// 135deg #4960F9 -> #1937FE. High-emphasis actions and hero cards.
  final LinearGradient primaryGradient;

  /// 135deg #4A00E0 -> #8E2DE2. Insights and highlights, used sparingly.
  final LinearGradient secondaryGradient;

  final Color glowCyan;
  final Color glowViolet;

  /// Balance and neutral totals.
  final Color keyFigure;

  /// Income text (accessible contrast).
  final Color income;

  /// Income icons and fills.
  final Color incomeAccent;
  final Color incomeContainer;

  /// Expense text (accessible contrast).
  final Color expense;

  /// Expense icons and fills.
  final Color expenseAccent;
  final Color expenseContainer;

  /// Budget progress at 80% or more.
  final Color warning;

  /// Hairline card border. Transparent in light mode.
  final Color cardBorder;

  /// Level 1 elevation. Empty in dark mode, which uses tonal surfaces.
  final List<BoxShadow> cardShadow;

  /// Level 3 elevation for the add button and other floating elements.
  final List<BoxShadow> floatingShadow;

  static const _brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF4960F9), Color(0xFF1937FE)],
  );

  static const _accentGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF4A00E0), Color(0xFF8E2DE2)],
  );

  static const light = AppPalette(
    primaryGradient: _brandGradient,
    secondaryGradient: _accentGradient,
    glowCyan: Color(0x403AF9EF),
    glowViolet: Color(0x38C72FF8),
    keyFigure: Color(0xFF2D99FF),
    income: Color(0xFF047857),
    incomeAccent: Color(0xFF10B981),
    incomeContainer: Color(0xFFECFDF5),
    expense: Color(0xFFDC2626),
    expenseAccent: Color(0xFFEF4444),
    expenseContainer: Color(0xFFFEF2F2),
    warning: Color(0xFFF59E0B),
    cardBorder: Colors.transparent,
    cardShadow: [
      BoxShadow(
        color: Color(0x0D0F172A),
        blurRadius: 20,
        spreadRadius: -2,
        offset: Offset(0, 4),
      ),
    ],
    floatingShadow: [
      BoxShadow(
        color: Color(0x661937FE),
        blurRadius: 24,
        offset: Offset(0, 8),
      ),
    ],
  );

  static const dark = AppPalette(
    primaryGradient: _brandGradient,
    secondaryGradient: _accentGradient,
    glowCyan: Color(0x403AF9EF),
    glowViolet: Color(0x38C72FF8),
    keyFigure: Color(0xFF60A5FA),
    income: Color(0xFF34D399),
    incomeAccent: Color(0xFF34D399),
    incomeContainer: Color(0xFF064E3B),
    expense: Color(0xFFF87171),
    expenseAccent: Color(0xFFF87171),
    expenseContainer: Color(0xFF7F1D1D),
    warning: Color(0xFFFBBF24),
    cardBorder: Color(0x0FFFFFFF),
    cardShadow: [],
    floatingShadow: [
      BoxShadow(
        color: Color(0x594960F9),
        blurRadius: 24,
      ),
    ],
  );

  @override
  AppPalette copyWith({
    LinearGradient? primaryGradient,
    LinearGradient? secondaryGradient,
    Color? glowCyan,
    Color? glowViolet,
    Color? keyFigure,
    Color? income,
    Color? incomeAccent,
    Color? incomeContainer,
    Color? expense,
    Color? expenseAccent,
    Color? expenseContainer,
    Color? warning,
    Color? cardBorder,
    List<BoxShadow>? cardShadow,
    List<BoxShadow>? floatingShadow,
  }) {
    return AppPalette(
      primaryGradient: primaryGradient ?? this.primaryGradient,
      secondaryGradient: secondaryGradient ?? this.secondaryGradient,
      glowCyan: glowCyan ?? this.glowCyan,
      glowViolet: glowViolet ?? this.glowViolet,
      keyFigure: keyFigure ?? this.keyFigure,
      income: income ?? this.income,
      incomeAccent: incomeAccent ?? this.incomeAccent,
      incomeContainer: incomeContainer ?? this.incomeContainer,
      expense: expense ?? this.expense,
      expenseAccent: expenseAccent ?? this.expenseAccent,
      expenseContainer: expenseContainer ?? this.expenseContainer,
      warning: warning ?? this.warning,
      cardBorder: cardBorder ?? this.cardBorder,
      cardShadow: cardShadow ?? this.cardShadow,
      floatingShadow: floatingShadow ?? this.floatingShadow,
    );
  }

  @override
  AppPalette lerp(AppPalette? other, double t) {
    if (other == null) return this;
    return AppPalette(
      primaryGradient:
          LinearGradient.lerp(primaryGradient, other.primaryGradient, t)!,
      secondaryGradient:
          LinearGradient.lerp(secondaryGradient, other.secondaryGradient, t)!,
      glowCyan: Color.lerp(glowCyan, other.glowCyan, t)!,
      glowViolet: Color.lerp(glowViolet, other.glowViolet, t)!,
      keyFigure: Color.lerp(keyFigure, other.keyFigure, t)!,
      income: Color.lerp(income, other.income, t)!,
      incomeAccent: Color.lerp(incomeAccent, other.incomeAccent, t)!,
      incomeContainer: Color.lerp(incomeContainer, other.incomeContainer, t)!,
      expense: Color.lerp(expense, other.expense, t)!,
      expenseAccent: Color.lerp(expenseAccent, other.expenseAccent, t)!,
      expenseContainer:
          Color.lerp(expenseContainer, other.expenseContainer, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      cardBorder: Color.lerp(cardBorder, other.cardBorder, t)!,
      cardShadow: BoxShadow.lerpList(cardShadow, other.cardShadow, t)!,
      floatingShadow:
          BoxShadow.lerpList(floatingShadow, other.floatingShadow, t)!,
    );
  }
}

extension AppPaletteContext on BuildContext {
  AppPalette get palette => Theme.of(this).extension<AppPalette>()!;
}
