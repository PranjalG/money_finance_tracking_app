import 'package:expense_tracker/app/theme/app_palette.dart';
import 'package:material_ui/material_ui.dart';

/// Primary pill button with the brand gradient (DESIGN.md "Primary Gradient
/// Button"): 56px high, white SemiBold label.
class GradientButton extends StatelessWidget {
  const GradientButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.expand = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  /// Fill the available width instead of sizing to the label.
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    final textStyle = Theme.of(context)
        .textTheme
        .titleMedium
        ?.copyWith(color: Colors.white);

    final content = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null) ...[
          Icon(icon, color: Colors.white, size: 20),
          const SizedBox(width: 8),
        ],
        Flexible(
          child: Text(
            label,
            style: textStyle,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );

    return Semantics(
      button: true,
      enabled: enabled,
      child: Opacity(
        opacity: enabled ? 1 : 0.5,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56, minWidth: 160),
          child: Material(
            type: MaterialType.transparency,
            child: Ink(
              decoration: ShapeDecoration(
                shape: const StadiumBorder(),
                gradient: context.palette.primaryGradient,
              ),
              child: InkWell(
                onTap: onPressed,
                customBorder: const StadiumBorder(),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Center(widthFactor: 1, child: content),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
