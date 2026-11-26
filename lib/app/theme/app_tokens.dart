/// Layout tokens from docs/design/DESIGN.md (8pt rhythm).
abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 40;
  static const double xxxl = 56;

  /// Horizontal page margin on mobile.
  static const double pageMargin = 16;
}

/// Corner radii from docs/design/DESIGN.md.
abstract final class AppRadius {
  static const double sm = 8;
  static const double md = 16;

  /// Buttons, inputs, list items.
  static const double control = 28;

  /// Primary cards and containers.
  static const double card = 32;

  /// Bottom sheet top corners.
  static const double sheet = 36;

  /// Bottom corners of the gradient header.
  static const double header = 40;

  static const double pill = 999;
}

/// Width breakpoints from docs/design/DESIGN.md.
abstract final class AppBreakpoints {
  /// Below this width: phone layout with bottom navigation.
  static const double medium = 640;

  /// From this width: desktop layout with extended navigation.
  static const double expanded = 1024;
}
