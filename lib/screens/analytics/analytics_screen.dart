import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/currency_provider.dart';
import '../../utils/currency_formatter.dart';
import '../../providers/transaction_provider.dart';
import '../../widgets/analytics_card.dart';
import '../../widgets/expense_pie_chart.dart';
import '../../widgets/monthly_bar_chart.dart';
import '../../widgets/income_expense_ratio_chart.dart';
import '../../widgets/category_comparison_chart.dart';
import '../../widgets/savings_trend_chart.dart';

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TransactionProvider>();
    final currency =
    context.watch<CurrencyProvider>().selectedCurrency;
    

    return Scaffold(
      appBar: AppBar(
        title: const Text("Analytics"),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
AnalyticsCard(
  icon: Icons.account_balance_wallet,
  title: "Current Balance",
  value: CurrencyFormatter.format(
    currency,
    provider.balance,
  ),
  color: Colors.blue,
),

          AnalyticsCard(
            icon: Icons.arrow_downward,
            title: "Total Income",
            value: CurrencyFormatter.format(
  currency,
  provider.totalIncome,
),
            color: Colors.green,
          ),

          AnalyticsCard(
            icon: Icons.arrow_upward,
            title: "Total Expense",
value: CurrencyFormatter.format(
  currency,
  provider.totalExpense,
),
            color: Colors.red,
          ),

          AnalyticsCard(
            icon: Icons.receipt_long,
            title: "Transactions",
            value: provider.totalTransactions.toString(),
            color: Colors.orange,
          ),

          AnalyticsCard(
            icon: Icons.trending_down,
            title: "Average Expense",
value: CurrencyFormatter.format(
  currency,
  provider.averageExpense,
),
            color: Colors.red,
          ),

          AnalyticsCard(
            icon: Icons.trending_up,
            title: "Average Income",
value: CurrencyFormatter.format(
  currency,
  provider.averageIncome,
),
            color: Colors.green,
          ),

          if (provider.largestExpense != null)
            AnalyticsCard(
              icon: Icons.warning,
              title: "Largest Expense",
value:
"${provider.largestExpense!.title} (${CurrencyFormatter.format(
  currency,
  provider.largestExpense!.amount,
)})",
              color: Colors.red,
            ),

          if (provider.largestIncome != null)
            AnalyticsCard(
              icon: Icons.star,
              title: "Largest Income",
              value:
"${provider.largestIncome!.title} (${CurrencyFormatter.format(
  currency,
  provider.largestIncome!.amount,
)})",
              color: Colors.green,
            ),
const SizedBox(height: 25),

const Text(
  "Top Spending Categories",
  style: TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.bold,
  ),
),

const SizedBox(height: 10),
if (provider.sortedCategories.isEmpty)

const Card(
  child: Padding(
    padding: EdgeInsets.all(20),
    child: Center(
      child: Text("No Expense Data"),
    ),
  ),
)

else

...provider.sortedCategories.map((category) {

  return Card(
    child: ListTile(

      leading: CircleAvatar(
        child: Text(
          category.key[0],
        ),
      ),

      title: Text(category.key),

      trailing: Text(
CurrencyFormatter.format(
  currency,
  category.value,
),
        style: const TextStyle(
          fontWeight: FontWeight.bold,
        ),
      ),

    ),
  );

}),
const SizedBox(height: 25),

ExpensePieChart(
  data: provider.categoryExpenses,
),

const SizedBox(height: 25),

MonthlyBarChart(
  income: provider.monthlyIncome,
  expense: provider.monthlyExpense,
),
IncomeExpenseRatioChart(
  income: provider.totalIncome,
  expense: provider.totalExpense,
),

const SizedBox(height: 20),
const SizedBox(height: 20),

CategoryComparisonChart(
  categoryData: provider.categoryExpenses,
),
const SizedBox(height: 20),

SavingsTrendChart(
  savings: provider.monthlySavings,
),
        ],
        
      ),
      
    );
  }
}