import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class ExpensePieChart extends StatelessWidget {
  final Map<String, double> data;

  const ExpensePieChart({
    super.key,
    required this.data,
  });

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) {
      return const Card(
        child: SizedBox(
          height: 250,
          child: Center(
            child: Text("No Expense Data"),
          ),
        ),
      );
    }

    final colors = [
      Colors.blue,
      Colors.red,
      Colors.orange,
      Colors.green,
      Colors.purple,
      Colors.teal,
      Colors.brown,
      Colors.indigo,
      Colors.pink,
    ];

    final total = data.values.fold(0.0, (a, b) => a + b);

    int index = 0;

    return Card(
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [

            const Text(
              "Expense Distribution",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 20),

            SizedBox(
              height: 220,
              child: PieChart(
                PieChartData(
                  sections: data.entries.map((entry) {

                    final section = PieChartSectionData(
                      color: colors[index % colors.length],
                      value: entry.value,
                      radius: 60,
                      title:
                          "${((entry.value / total) * 100).toStringAsFixed(0)}%",
                      titleStyle: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    );

                    index++;

                    return section;

                  }).toList(),
                ),
              ),
            ),

            const SizedBox(height: 20),

            ...data.entries.toList().asMap().entries.map((e) {

              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [

                    Container(
                      width: 14,
                      height: 14,
                      decoration: BoxDecoration(
                        color: colors[e.key % colors.length],
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),

                    const SizedBox(width: 10),

                    Expanded(
                      child: Text(e.value.key),
                    ),

                    Text(
                      "₹${e.value.value.toStringAsFixed(0)}",
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    )

                  ],
                ),
              );

            })

          ],
        ),
      ),
    );
  }
}