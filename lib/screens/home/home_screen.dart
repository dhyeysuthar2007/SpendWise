import 'package:flutter/material.dart';

import '../../widgets/balance_card.dart';
import '../../widgets/action_card.dart';
import '../add_transaction/add_income_screen.dart';
import '../add_transaction/add_expense_screen.dart';
import '../../providers/currency_provider.dart';
import '../../utils/currency_formatter.dart';
import 'package:provider/provider.dart';
import '../../providers/transaction_provider.dart';
import '../../model/transaction_model.dart';
import 'package:intl/intl.dart';


class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final hour = DateTime.now().hour;
    final provider = context.watch<TransactionProvider>();
    final currency = context.watch<CurrencyProvider>().selectedCurrency;
    String greeting;

    if (hour < 12) {
      greeting = "Good Morning";
    } else if (hour < 17) {
      greeting = "Good Afternoon";
    } else {
      greeting = "Good Evening";
    }

    return Scaffold(
      backgroundColor: const Color(0xfff5f7fb),

      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              greeting,
              style: const TextStyle(
                color: Colors.grey,
                fontSize: 15,
              ),
            ),

            const Text(
              "Welcome Back 👋",
              style: TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),

      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [

        BalanceCard(
  balance: provider.balance,
  income: provider.totalIncome,
  expense: provider.totalExpense,
),
const SizedBox(height: 45),
        const Text(
          "Quick Actions",
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 30),

        Row(
          children: [

            ActionCard(
              icon: Icons.arrow_downward,
              title: "Add Income",
              color: Colors.green,
              onTap: () {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => const AddIncomeScreen(),
    ),
  );
},
            ),

            SizedBox(width: 16),

            ActionCard(
              icon: Icons.arrow_upward,
              title: "Add Expense",
              color: Colors.red,
              onTap: () {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => const AddExpenseScreen(),
    ),
  );
},
            ),

          ],
        ),
const SizedBox(height: 30),

const Text(
  "Recent Transactions",
  style: TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.bold,
  ),
),

const SizedBox(height: 10),

if (provider.transactions.isEmpty)
  const Center(
    child: Padding(
      padding: EdgeInsets.all(20),
      child: Text("No Transactions"),
    ),
  )
else
  ...provider.transactions.reversed.take(5).map((transaction) {
    return ListTile(
      leading: Icon(
        transaction.type == TransactionType.income
            ? Icons.arrow_downward
            : Icons.arrow_upward,
        color: transaction.type == TransactionType.income
            ? Colors.green
            : Colors.red,
      ),
      title: Text(
  transaction.title,
  style: TextStyle(
    fontWeight: FontWeight.w600,
    color: transaction.type == TransactionType.income
        ? Colors.green.shade700
        : Colors.red.shade700,
  ),
),
      subtitle: Text(
  "${transaction.category} • ${DateFormat("dd MMM").format(transaction.dateTime)}",
),
trailing: Text(
  "${transaction.type == TransactionType.income ? "+" : "-"}${CurrencyFormatter.format(
  currency,
  transaction.amount,
)}",
  style: TextStyle(
    color: transaction.type == TransactionType.income
        ? Colors.green
        : Colors.red,
    fontWeight: FontWeight.bold,
    fontSize: 16,
  ),
),
    );
  }),
                ],
                
              ),
              
            );
            
          }
        }