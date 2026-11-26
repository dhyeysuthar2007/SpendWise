import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../../providers/transaction_provider.dart';
import '../../model/transaction_model.dart';
import '../add_transaction/add_income_screen.dart';
import '../add_transaction/add_expense_screen.dart';
import '../../providers/currency_provider.dart';
import '../../utils/currency_formatter.dart';

enum FilterType {
  all,
  income,
  expense,
}
  enum SortType {
  newest,
  oldest,
  highest,
  lowest,
}
class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final TextEditingController searchController = TextEditingController();
  SortType selectedSort = SortType.newest;
  String searchText = "";

  FilterType selectedFilter = FilterType.all;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TransactionProvider>();
    final currency = context.watch<CurrencyProvider>().selectedCurrency;

    List<TransactionModel> transactions =
        provider.transactions.reversed.toList();

    // Search
    transactions = transactions.where((transaction) {
      final query = searchText.toLowerCase();

      return transaction.title.toLowerCase().contains(query) ||
          transaction.category.toLowerCase().contains(query) ||
          transaction.description.toLowerCase().contains(query);
    }).toList();

    // Filter
if (selectedFilter == FilterType.income) {
  transactions = transactions
      .where((e) => e.type == TransactionType.income)
      .toList();
}

if (selectedFilter == FilterType.expense) {
  transactions = transactions
      .where((e) => e.type == TransactionType.expense)
      .toList();
}

// Sort
switch (selectedSort) {
  case SortType.newest:
    transactions.sort(
      (a, b) => b.dateTime.compareTo(a.dateTime),
    );
    break;

  case SortType.oldest:
    transactions.sort(
      (a, b) => a.dateTime.compareTo(b.dateTime),
    );
    break;

  case SortType.highest:
    transactions.sort(
      (a, b) => b.amount.compareTo(a.amount),
    );
    break;

  case SortType.lowest:
    transactions.sort(
      (a, b) => a.amount.compareTo(b.amount),
    );
    break;
}

return Scaffold(
      backgroundColor: const Color(0xfff5f7fb),

      appBar: AppBar(
        title: const Text("Transaction History"),
        centerTitle: true,
      ),

      body: Column(
        children: [

          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: searchController,
              decoration: InputDecoration(
                hintText: "Search...",
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide.none,
                ),
              ),
              onChanged: (value) {
                setState(() {
                  searchText = value;
                });
              },
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [

                ChoiceChip(
                  label: const Text("All"),
                  selected: selectedFilter == FilterType.all,
                  onSelected: (_) {
                    setState(() {
                      selectedFilter = FilterType.all;
                    });
                  },
                ),

                const SizedBox(width: 10),

                ChoiceChip(
                  label: const Text("Income"),
                  selected: selectedFilter == FilterType.income,
                  onSelected: (_) {
                    setState(() {
                      selectedFilter = FilterType.income;
                    });
                  },
                ),

                const SizedBox(width: 10),

                ChoiceChip(
                  label: const Text("Expense"),
                  selected: selectedFilter == FilterType.expense,
                  onSelected: (_) {
                    setState(() {
                      selectedFilter = FilterType.expense;
                    });
                  },
                ),

              ],
            ),
          ),

          const SizedBox(height: 15),

Padding(
  padding: const EdgeInsets.symmetric(horizontal: 16),
  child: Row(
    children: [

      const Text(
        "Sort",
        style: TextStyle(
          fontWeight: FontWeight.bold,
        ),
      ),

      const Spacer(),

      DropdownButton<SortType>(
        value: selectedSort,
        underline: const SizedBox(),

        items: const [

          DropdownMenuItem(
            value: SortType.newest,
            child: Text("Newest"),
          ),

          DropdownMenuItem(
            value: SortType.oldest,
            child: Text("Oldest"),
          ),

          DropdownMenuItem(
            value: SortType.highest,
            child: Text("Highest Amount"),
          ),

          DropdownMenuItem(
            value: SortType.lowest,
            child: Text("Lowest Amount"),
          ),

        ],

        onChanged: (value) {
          setState(() {
            selectedSort = value!;
          });
        },
      ),
    ],
  ),
),

const SizedBox(height: 15),

          Expanded(
            child: transactions.isEmpty
                ? const Center(
                    child: Text(
                      "No Transactions Found",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  )
                : ListView.builder(
                    itemCount: transactions.length,
                    itemBuilder: (context, index) {

                      final transaction = transactions[index];

                      return Dismissible(
                        key: ValueKey(transaction.hashCode),

                        direction: DismissDirection.endToStart,

                        background: Container(
                          margin: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.red,
                            borderRadius: BorderRadius.circular(15),
                          ),
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 20),
                          child: const Icon(
                            Icons.delete,
                            color: Colors.white,
                          ),
                        ),

                        onDismissed: (_) {
                          provider.deleteTransaction(transaction);
                        },

                        child: Card(
                          elevation: 2,
                          margin: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),

                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),

                          child: ListTile(
onTap: () {

  if (transaction.type == TransactionType.income) {

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AddIncomeScreen(
          transaction: transaction,
        ),
      ),
    );

  } else {

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AddExpenseScreen(
          transaction: transaction,
        ),
      ),
    );

  }

},
                            leading: CircleAvatar(
                              backgroundColor:
                                  transaction.type ==
                                          TransactionType.income
                                      ? Colors.green.shade100
                                      : Colors.red.shade100,

                              child: Icon(
                                transaction.type ==
                                        TransactionType.income
                                    ? Icons.arrow_downward
                                    : Icons.arrow_upward,
                                color:
                                    transaction.type ==
                                            TransactionType.income
                                        ? Colors.green
                                        : Colors.red,
                              ),
                            ),

                            title: Text(
                              transaction.title,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),

                            subtitle: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [

                                Text(transaction.category),

                                const SizedBox(height: 4),

                                Text(
                                  DateFormat(
                                    "dd MMM yyyy • hh:mm a",
                                  ).format(transaction.dateTime),
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            ),

                            trailing: Text(
                              "${transaction.type == TransactionType.income ? "+" : "-"}${CurrencyFormatter.format(
  currency,
  transaction.amount,
)}",
                              style: TextStyle(
                                color:
                                    transaction.type ==
                                            TransactionType.income
                                        ? Colors.green
                                        : Colors.red,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}