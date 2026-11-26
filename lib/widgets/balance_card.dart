import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/currency_provider.dart';
import '../utils/currency_formatter.dart';
class BalanceCard extends StatelessWidget {
    final double balance;
  final double income;
  final double expense;

  const BalanceCard({
    super.key,
    required this.balance,
    required this.income,
    required this.expense,
  });

  @override
  Widget build(BuildContext context) {
    final currency =
    context.watch<CurrencyProvider>().selectedCurrency;
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const LinearGradient(
          colors: [
            Color(0xFF2563EB),
            Color(0xFF4F46E5),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withOpacity(.25),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Total Balance",
            style: TextStyle(
              color: Colors.white70,
              fontSize: 15,
            ),
          ),

          const SizedBox(height: 8),

Text(
  CurrencyFormatter.format(
  currency,
  balance,
),
  style: const TextStyle(
    fontSize: 36,
    color: Colors.white,
    fontWeight: FontWeight.bold,
  ),
),

          const SizedBox(height: 28),

          Row(
            children: [
              Expanded(
                child: _infoTile(
                  Icons.arrow_downward,
                  "Income",
                  CurrencyFormatter.format(
  currency,
  income,
),
                  Colors.greenAccent,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _infoTile(
                  Icons.arrow_upward,
                  "Expense",
                  CurrencyFormatter.format(
  currency,
  expense,
),
                  Colors.redAccent,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

Widget _infoTile(
  IconData icon,
  String title,
  String amount,
  Color color,
) {
  return Row(
    children: [
      CircleAvatar(
        radius: 18,
        backgroundColor: Colors.white24,
        child: Icon(
          icon,
          color: color,
          size: 18,
        ),
      ),

      const SizedBox(width: 10),

      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          Text(
            title,
            style: const TextStyle(
              color: Colors.white70,
            ),
          ),

          Text(
            amount,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),

        ],
      ),
    ],
  );
}
}