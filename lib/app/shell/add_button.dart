import 'package:expense_tracker/app/theme/app_palette.dart';
import 'package:material_ui/material_ui.dart';

/// Round gradient "+" button at the centre of the navigation
/// (DESIGN.md "Floating Action Button"): 60px, brand gradient, white icon.
class AddButton extends StatelessWidget {
  const AddButton({super.key, required this.onPressed, this.size = 60});

  final VoidCallback onPressed;
  final double size;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Tooltip(
      message: 'Add transaction',
      child: Semantics(
        button: true,
        label: 'Add transaction',
        excludeSemantics: true,
        child: SizedBox.square(
          dimension: size,
          child: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: palette.floatingShadow,
            ),
            child: Material(
              type: MaterialType.transparency,
              child: Ink(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: palette.primaryGradient,
                ),
                child: InkWell(
                  onTap: onPressed,
                  customBorder: const CircleBorder(),
                  child: Icon(
                    Icons.add_rounded,
                    color: Colors.white,
                    size: size / 2,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
