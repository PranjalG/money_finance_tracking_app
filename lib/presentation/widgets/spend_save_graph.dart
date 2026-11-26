import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

class SavingsSpendingBarChart extends StatelessWidget {
  final List<double> data = [50, -30, 20, -10, 60, -40, 10];

  SavingsSpendingBarChart({super.key}); // + = spend more, - = save more

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 100,
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          gridData: const FlGridData(show: true),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            leftTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: true, reservedSize: 40),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
                  if (value.toInt() >= 0 && value.toInt() < days.length) {
                    return Text(days[value.toInt()]);
                  }
                  return const SizedBox();
                },
              ),
            ),
          ),
          barGroups: List.generate(data.length, (index) {
            return BarChartGroupData(
              x: index,
              barRods: [
                BarChartRodData(
                  toY: data[index],
                  color: data[index] >= 0 ? Colors.red : Colors.green,
                  width: 20,
                  borderRadius: BorderRadius.zero,
                  fromY: 0,
                ),
              ],
            );
          }),
        ),
      ),
    );
  }
}
