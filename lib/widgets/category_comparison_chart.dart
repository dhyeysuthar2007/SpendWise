import 'package:flutter/material.dart';

class CategoryComparisonChart extends StatelessWidget {
  final Map<String, double> categoryData;

  const CategoryComparisonChart({
    super.key,
    required this.categoryData,
  });

  @override
  Widget build(BuildContext context) {
    if (categoryData.isEmpty) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(30),
          child: Center(
            child: Text("No expense data available"),
          ),
        ),
      );
    }

    final categories = categoryData.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final maxAmount = categories.first.value;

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
              "Category Comparison",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 25),

            ...categories.map((category) {

              final progress = category.value / maxAmount;

              return Padding(
                padding: const EdgeInsets.only(bottom: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    Row(
                      mainAxisAlignment:
                          MainAxisAlignment.spaceBetween,
                      children: [

                        Text(
                          category.key,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),

                        Text(
                          "₹${category.value.toStringAsFixed(0)}",
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.blue,
                          ),
                        ),

                      ],
                    ),

                    const SizedBox(height: 8),

                    ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 12,
                        backgroundColor:
                            Colors.grey.shade300,
                        valueColor:
                            AlwaysStoppedAnimation<Color>(
                          _barColor(progress),
                        ),
                      ),
                    ),

                  ],
                ),
              );

            }),

          ],
        ),
      ),
    );
  }

  Color _barColor(double progress) {

    if (progress >= 0.8) {
      return Colors.red;
    }

    if (progress >= 0.6) {
      return Colors.orange;
    }

    if (progress >= 0.4) {
      return Colors.amber;
    }

    return Colors.green;
  }
}