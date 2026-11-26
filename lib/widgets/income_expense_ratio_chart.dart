import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class IncomeExpenseRatioChart extends StatelessWidget {
  final double income;
  final double expense;

  const IncomeExpenseRatioChart({
    super.key,
    required this.income,
    required this.expense,
  });

  @override
  Widget build(BuildContext context) {
    final total = income + expense;

final double incomePercent =
    total == 0 ? 0.0 : (income / total) * 100.0;

final double expensePercent =
    total == 0 ? 0.0 : (expense / total) * 100.0;

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [

            const Text(
              "Income vs Expense",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 20),

            SizedBox(
              height: 240,
              child: Stack(
                alignment: Alignment.center,
                children: [

                  PieChart(
                    PieChartData(
                      centerSpaceRadius: 70,
                      sectionsSpace: 4,
                      startDegreeOffset: -90,
                      sections: [

                        PieChartSectionData(
                          value: income,
                          color: Colors.green,
                          radius: 22,
                          showTitle: false,
                        ),

                        PieChartSectionData(
                          value: expense,
                          color: Colors.red,
                          radius: 22,
                          showTitle: false,
                        ),

                      ],
                    ),
                  ),

                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [

                      Text(
                        "${incomePercent.toStringAsFixed(0)}%",
                        style: const TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const Text(
                        "Income",
                        style: TextStyle(
                          color: Colors.grey,
                        ),
                      ),

                    ],
                  ),

                ],
              ),
            ),

            const SizedBox(height: 25),

            Row(
              mainAxisAlignment:
                  MainAxisAlignment.spaceEvenly,
              children: [

                _infoTile(
                  Colors.green,
                  "Income",
                  income,
                  incomePercent,
                ),

                _infoTile(
                  Colors.red,
                  "Expense",
                  expense,
                  expensePercent,
                ),

              ],
            ),

          ],
        ),
      ),
    );
  }

  Widget _infoTile(
    Color color,
    String title,
    double amount,
    double percent,
  ) {
    return Column(
      children: [

        CircleAvatar(
          radius: 8,
          backgroundColor: color,
        ),

        const SizedBox(height: 8),

        Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 4),

        Text(
          "₹${amount.toStringAsFixed(0)}",
        ),

        Text(
          "${percent.toStringAsFixed(1)}%",
          style: const TextStyle(
            color: Colors.grey,
          ),
        ),

      ],
    );
  }
}