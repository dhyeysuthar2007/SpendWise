import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../providers/transaction_provider.dart';
import '../../providers/currency_provider.dart';
import '../../model/transaction_model.dart';

class AddExpenseScreen extends StatefulWidget {
    final TransactionModel? transaction;

  const AddExpenseScreen({
    super.key,
    this.transaction,
  });

  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {
@override
void initState() {
  super.initState();

  if (widget.transaction != null) {
amountController.text =
    widget.transaction!.amount.toString();

paidToController.text =
    widget.transaction!.title;

descriptionController.text =
    widget.transaction!.description;

selectedCategory =
    widget.transaction!.category;
  }
}
  final _formKey = GlobalKey<FormState>();

  final TextEditingController amountController = TextEditingController();
  final TextEditingController paidToController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();

  final List<String> categories = [
    'Food',
    'Travel',
    'Shopping',
    'Bills',
    'Education',
    'Medical',
    'Fuel',
    'Entertainment',
    'Other',
  ];

  String selectedCategory = 'Food';

  @override
  Widget build(BuildContext context) {
    final displayDate = widget.transaction?.dateTime ?? DateTime.now();

    return Scaffold(
      appBar: AppBar(
        title: Text(
  widget.transaction == null
      ? "Add Expense"
      : "Edit Expense",
),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [

              TextFormField(
                controller: amountController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: "Amount",
                  border: OutlineInputBorder(),
                  prefixText: "${context.watch<CurrencyProvider>().selectedCurrency.symbol} ",
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return "Enter amount";
                  }
                  return null;
                },
              ),

              const SizedBox(height: 20),

              TextFormField(
                controller: paidToController,
                decoration: const InputDecoration(
                  labelText: "Paid To",
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return "Enter name";
                  }
                  return null;
                },
              ),

              const SizedBox(height: 20),

              DropdownButtonFormField<String>(
                value: selectedCategory,
                decoration: const InputDecoration(
                  labelText: "Category",
                  border: OutlineInputBorder(),
                ),
                items: categories.map((e) {
                  return DropdownMenuItem(
                    value: e,
                    child: Text(e),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    selectedCategory = value!;
                  });
                },
              ),

              const SizedBox(height: 20),

              TextFormField(
                controller: descriptionController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: "Description",
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 20),

              ListTile(
                leading: const Icon(Icons.calendar_today),
                title: Text(
                  DateFormat('dd MMM yyyy').format(displayDate),
                ),
              ),

              ListTile(
                leading: const Icon(Icons.access_time),
                title: Text(
                  DateFormat('hh:mm a').format(displayDate),
                ),
              ),

              const SizedBox(height: 30),

              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: () {

                    if (_formKey.currentState!.validate()) {

final transaction = TransactionModel(
  amount: double.parse(amountController.text),
  title: paidToController.text,
  category: selectedCategory,
  description: descriptionController.text,
  dateTime: widget.transaction?.dateTime ?? DateTime.now(),
  type: TransactionType.expense,
);

final provider =
    context.read<TransactionProvider>();

if (widget.transaction == null) {
  provider.addTransaction(transaction);
} else {
  provider.updateTransaction(
    widget.transaction!,
    transaction,
  );
}

Navigator.pop(context);

                    }

                  },
child: Text(
  widget.transaction == null
      ? "Save Expense"
      : "Update Expense",
  style: const TextStyle(fontSize: 18),
),
                ),
              )

            ],
          ),
        ),
      ),
    );
  }
}