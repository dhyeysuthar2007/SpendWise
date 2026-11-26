import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class MonthlyBarChart extends StatelessWidget {
  final Map<int, double> income;
  final Map<int, double> expense;

  const MonthlyBarChart({
    super.key,
    required this.income,
    required this.expense,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Monthly Income vs Expense",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 20),

            SizedBox(
              height: 320,
              child: Row(
                children: [

                  /// Fixed Y Axis
                  SizedBox(
                    width: 45,
                    child: Column(
                      mainAxisAlignment:
                          MainAxisAlignment.spaceBetween,
                      children: List.generate(7, (index) {
                        final value =
                            (_maxY() / 6 * (6 - index));

                        return Text(
                          value == 0
                              ? "0"
                              : "${(value / 1000).round()}K",
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                          ),
                        );
                      }),
                    ),
                  ),

                  const SizedBox(width: 10),

                  /// Scrollable Chart
                  Expanded(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: SizedBox(
                        width: 900,
                        child: BarChart(
                          BarChartData(
                            minY: 0,
                            maxY: _maxY(),

                            alignment:
                                BarChartAlignment.spaceAround,

                            borderData:
                                FlBorderData(show: false),

                            gridData: FlGridData(
                              drawVerticalLine: false,
                              horizontalInterval: 1000,
                            ),

                            titlesData: FlTitlesData(
                              leftTitles: const AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: false,
                                ),
                              ),

                              rightTitles: const AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: false,
                                ),
                              ),

                              topTitles: const AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: false,
                                ),
                              ),

                              bottomTitles: AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: true,
                                  reservedSize: 35,
                                  interval: 1,
                                  getTitlesWidget:
                                      (value, meta) {

                                    const months = [
                                      '',
                                      'Jan',
                                      'Feb',
                                      'Mar',
                                      'Apr',
                                      'May',
                                      'Jun',
                                      'Jul',
                                      'Aug',
                                      'Sep',
                                      'Oct',
                                      'Nov',
                                      'Dec',
                                    ];

                                    if (value.toInt() < 1 ||
                                        value.toInt() > 12) {
                                      return const SizedBox();
                                    }

                                    return Padding(
                                      padding:
                                          const EdgeInsets.only(
                                              top: 8),
                                      child: Text(
                                        months[value.toInt()],
                                        style:
                                            const TextStyle(
                                          fontSize: 11,
                                          fontWeight:
                                              FontWeight.w600,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ),

                            barGroups: List.generate(
                              12,
                              (index) {
                                final month = index + 1;

                                return BarChartGroupData(
                                  x: month,
                                  barsSpace: 8,
                                  barRods: [

                                    BarChartRodData(
                                      toY:
                                          income[month] ?? 0,
                                      width: 14,
                                      color: Colors.green,
                                      borderRadius:
                                          BorderRadius.circular(
                                              6),
                                    ),

                                    BarChartRodData(
                                      toY:
                                          expense[month] ?? 0,
                                      width: 14,
                                      color: Colors.red,
                                      borderRadius:
                                          BorderRadius.circular(
                                              6),
                                    ),

                                  ],
                                );
                              },
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            const Divider(),

            const SizedBox(height: 10),

            const Row(
              mainAxisAlignment:
                  MainAxisAlignment.spaceEvenly,
              children: [

                Row(
                  children: [
                    Icon(
                      Icons.circle,
                      color: Colors.green,
                      size: 14,
                    ),
                    SizedBox(width: 6),
                    Text(
                      "Income",
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),

                Row(
                  children: [
                    Icon(
                      Icons.circle,
                      color: Colors.red,
                      size: 14,
                    ),
                    SizedBox(width: 6),
                    Text(
                      "Expense",
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),

              ],
            ),
          ],
        ),
      ),
    );
  }

  double _maxY() {
    double max = 1000;

    for (final value in income.values) {
      if (value > max) {
        max = value;
      }
    }

    for (final value in expense.values) {
      if (value > max) {
        max = value;
      }
    }

    return ((max / 1000).ceil() * 1000) + 1000;
  }
}