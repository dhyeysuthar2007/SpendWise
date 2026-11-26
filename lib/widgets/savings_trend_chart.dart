import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class SavingsTrendChart extends StatelessWidget {
  final Map<int, double> savings;

  const SavingsTrendChart({
    super.key,
    required this.savings,
  });

  @override
  Widget build(BuildContext context) {
    final List<FlSpot> spots = [];

    savings.forEach((month, value) {
      spots.add(
        FlSpot(
          month.toDouble(),
          value,
        ),
      );
    });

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
              "Savings Trend",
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
                  // Fixed Y Axis
                  SizedBox(
                    width: 45,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: List.generate(7, (index) {
                        final value = (_maxValue() / 6 * (6 - index));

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

                  // Scrollable Chart
                  Expanded(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: SizedBox(
                        width: 900,
                        child: LineChart(
                          LineChartData(
                            minX: 1,
                            maxX: 12,
                            minY: _minValue(),
                            maxY: _maxValue(),

                            borderData: FlBorderData(
                              show: false,
                            ),

                            gridData: FlGridData(
                              drawVerticalLine: false,
                              horizontalInterval: 1000,
                            ),

                            titlesData: FlTitlesData(
                              leftTitles: const AxisTitles(
                                sideTitles:
                                    SideTitles(showTitles: false),
                              ),

                              topTitles: const AxisTitles(
                                sideTitles:
                                    SideTitles(showTitles: false),
                              ),

                              rightTitles: const AxisTitles(
                                sideTitles:
                                    SideTitles(showTitles: false),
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

                            lineBarsData: [
                              LineChartBarData(
                                spots: spots,
                                isCurved: true,
                                color: Colors.blue,
                                barWidth: 4,

                                isStrokeCapRound: true,

                                dotData: const FlDotData(
                                  show: true,
                                ),

                                belowBarData: BarAreaData(
                                  show: true,
                                  color: Colors.blue
                                      .withOpacity(.15),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  double _maxValue() {
    if (savings.isEmpty) return 6000;

    double max = savings.values.first;

    for (final value in savings.values) {
      if (value > max) max = value;
    }

    return ((max / 1000).ceil() * 1000) + 1000;
  }

  double _minValue() {
    if (savings.isEmpty) return 0;

    double min = savings.values.first;

    for (final value in savings.values) {
      if (value < min) min = value;
    }

    if (min < 0) {
      return ((min / 1000).floor() * 1000) - 1000;
    }

    return 0;
  }
}