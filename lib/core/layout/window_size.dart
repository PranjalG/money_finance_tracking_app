import 'package:expense_tracker/app/theme/app_tokens.dart';
import 'package:flutter/widgets.dart';

/// Width class of the current window, per docs/design/DESIGN.md.
enum WindowSize {
  /// Phones (under 640px): bottom navigation bar.
  compact,

  /// Tablets and small windows (640-1023px): navigation rail.
  medium,

  /// Desktop and large windows (1024px and up): extended navigation.
  expanded;

  static WindowSize fromWidth(double width) {
    if (width < AppBreakpoints.medium) return WindowSize.compact;
    if (width < AppBreakpoints.expanded) return WindowSize.medium;
    return WindowSize.expanded;
  }

  static WindowSize of(BuildContext context) =>
      fromWidth(MediaQuery.sizeOf(context).width);
}
