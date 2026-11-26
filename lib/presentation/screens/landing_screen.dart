import 'package:expense_tracker/app/theme/app_palette.dart';
import 'package:expense_tracker/presentation/widgets/medium_gradient_button.dart';
import 'package:expense_tracker/presentation/widgets/spend_save_graph.dart';
import 'package:material_ui/material_ui.dart';

/// The original dashboard, shown as the Home tab until the new dashboard
/// replaces it (roadmap step 4). Navigation and the theme toggle moved to the
/// app shell and Settings.
class LandingScreen extends StatelessWidget {
  const LandingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final palette = context.palette;

    return Scaffold(
      body: SafeArea(
        child: SizedBox.expand(
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: double.infinity,
                height: MediaQuery.of(context).size.height * 0.36,
                decoration: BoxDecoration(
                  gradient: palette.primaryGradient,
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(40),
                    bottomRight: Radius.circular(40),
                  ),
                ),
              ),
              Positioned(
                top: MediaQuery.of(context).size.height * 0.28,
                left: 30,
                right: 20,
                child: Column(
                  children: [
                    Container(
                      height: 260,
                      decoration: BoxDecoration(
                        color: colors.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(40),
                        border: Border.all(color: palette.cardBorder),
                        boxShadow: palette.cardShadow,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.only(left: 36, right: 20),
                        child: Column(
                          children: [
                            const SizedBox(height: 30),
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    'Your total balance',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontFamily: 'Montserrat',
                                      fontWeight: FontWeight.w400,
                                      fontSize: 16,
                                      color: colors.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                const Icon(Icons.more_horiz_rounded, size: 16),
                              ],
                            ),
                            const SizedBox(height: 14),
                            Row(
                              children: [
                                Text(
                                  '₹ 86,300 ',
                                  style: TextStyle(
                                    fontFamily: 'Montserrat',
                                    fontWeight: FontWeight.w700,
                                    fontSize: 26,
                                    color: palette.keyFigure,
                                  ),
                                ),
                              ],
                            ),
                            SavingsSpendingBarChart(),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: MediaQuery.of(context).size.height * 0.04),
                    Container(
                      height: MediaQuery.of(context).size.height * 0.16,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(40),
                      ),
                      child: MediumGradientButton(
                        text: 'Check your\n Bank Accounts',
                        onTap: () {},
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
