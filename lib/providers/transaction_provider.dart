
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../model/transaction_model.dart';

class TransactionProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  final FirebaseAuth _auth = FirebaseAuth.instance;

  List<TransactionModel> _transactions = [];

  List<TransactionModel> get transactions =>
      List.unmodifiable(_transactions);

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  String? _activeUserId;

  late final StreamSubscription<User?> _authSubscription;

  TransactionProvider() {
    _authSubscription = _auth.authStateChanges().listen(
      (user) async {
        try {
          await _loadForUser(user);
        } catch (e) {
          debugPrint('Transaction loading error: $e');
        }
      },
    );
  }

  CollectionReference<Map<String, dynamic>> _userTransactions(
    String uid,
  ) {
    return _firestore
        .collection('users')
        .doc(uid)
        .collection('transactions');
  }

  // Load transactions for the currently logged-in user.
  Future<void> loadForCurrentUser() async {
    await _loadForUser(_auth.currentUser);
  }

  Future<void> _loadForUser(User? user) async {
    if (user == null) {
      _activeUserId = null;
      _transactions = [];
      _isLoading = false;
      _errorMessage = null;
      notifyListeners();
      return;
    }

    _activeUserId = user.uid;
    _transactions = [];
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final snapshot = await _userTransactions(user.uid)
          .orderBy('dateTime', descending: true)
          .get();

      // Do not display another account's data if the user
      // changed while the Firestore request was running.
      if (_auth.currentUser?.uid != user.uid ||
          _activeUserId != user.uid) {
        return;
      }

      _transactions = snapshot.docs.map((doc) {
        return TransactionModel.fromFirestore(
          doc.id,
          doc.data(),
        );
      }).toList();

    } catch (e) {
      if (_auth.currentUser?.uid == user.uid) {
        _errorMessage = e.toString();
      }
      rethrow;
    } finally {
      if (_activeUserId == user.uid) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  // Add transaction
  Future<void> addTransaction(
    TransactionModel transaction,
  ) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('Please log in first.');
    }

    final doc = await _userTransactions(user.uid).add(
      transaction.toFirestore(),
    );

    if (_auth.currentUser?.uid != user.uid) return;

    _transactions.insert(
      0,
      TransactionModel(
        firestoreId: doc.id,
        amount: transaction.amount,
        title: transaction.title,
        category: transaction.category,
        description: transaction.description,
        dateTime: transaction.dateTime,
        type: transaction.type,
      ),
    );

    notifyListeners();
  }

  // Delete transaction
  Future<void> deleteTransaction(
    TransactionModel transaction,
  ) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('Please log in first.');
    }

    final id = transaction.firestoreId;

    if (id == null) {
      throw Exception('Transaction ID is missing.');
    }

    await _userTransactions(user.uid).doc(id).delete();

    if (_auth.currentUser?.uid != user.uid) return;

    _transactions.removeWhere(
      (item) => item.firestoreId == id,
    );

    notifyListeners();
  }

  // Update transaction
  Future<void> updateTransaction(
    TransactionModel oldTransaction,
    TransactionModel newTransaction,
  ) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('Please log in first.');
    }

    final id = oldTransaction.firestoreId;

    if (id == null) {
      throw Exception('Transaction ID is missing.');
    }

    await _userTransactions(user.uid)
        .doc(id)
        .update(newTransaction.toFirestore());

    if (_auth.currentUser?.uid != user.uid) return;

    final index = _transactions.indexWhere(
      (item) => item.firestoreId == id,
    );

    if (index != -1) {
      _transactions[index] = TransactionModel(
        firestoreId: id,
        amount: newTransaction.amount,
        title: newTransaction.title,
        category: newTransaction.category,
        description: newTransaction.description,
        dateTime: newTransaction.dateTime,
        type: newTransaction.type,
      );
    }

    notifyListeners();
  }

  // Dashboard
  double get totalIncome {
    double total = 0;

    for (final t in transactions) {
      if (t.type == TransactionType.income) {
        total += t.amount;
      }
    }

    return total;
  }

  double get totalExpense {
    double total = 0;

    for (final t in transactions) {
      if (t.type == TransactionType.expense) {
        total += t.amount;
      }
    }

    return total;
  }

  double get balance => totalIncome - totalExpense;

  int get totalTransactions => transactions.length;

  int get totalIncomeTransactions =>
      transactions.where((e) => e.type == TransactionType.income).length;

  int get totalExpenseTransactions =>
      transactions.where((e) => e.type == TransactionType.expense).length;

  // Analytics
  double get averageExpense {
    final expenses = transactions
        .where((e) => e.type == TransactionType.expense)
        .toList();

    if (expenses.isEmpty) return 0;

    return totalExpense / expenses.length;
  }

  double get averageIncome {
    final income = transactions
        .where((e) => e.type == TransactionType.income)
        .toList();

    if (income.isEmpty) return 0;

    return totalIncome / income.length;
  }

  TransactionModel? get largestExpense {
    final expenses = transactions
        .where((e) => e.type == TransactionType.expense)
        .toList();

    if (expenses.isEmpty) return null;

    expenses.sort((a, b) => b.amount.compareTo(a.amount));

    return expenses.first;
  }

  TransactionModel? get largestIncome {
    final income = transactions
        .where((e) => e.type == TransactionType.income)
        .toList();

    if (income.isEmpty) return null;

    income.sort((a, b) => b.amount.compareTo(a.amount));

    return income.first;
  }

  // Category Analytics
  Map<String, double> get categoryExpenses {
    final Map<String, double> data = {};

    for (final transaction in transactions) {
      if (transaction.type == TransactionType.expense) {
        data.update(
          transaction.category,
          (value) => value + transaction.amount,
          ifAbsent: () => transaction.amount,
        );
      }
    }

    return data;
  }

  List<MapEntry<String, double>> get sortedCategories {
    final list = categoryExpenses.entries.toList();

    list.sort((a, b) => b.value.compareTo(a.value));

    return list;
  }

  // Monthly Analytics
  Map<int, double> get monthlyIncome {
    final Map<int, double> data = {};

    for (final t in transactions) {
      if (t.type == TransactionType.income) {
        data.update(
          t.dateTime.month,
          (value) => value + t.amount,
          ifAbsent: () => t.amount,
        );
      }
    }

    return data;
  }

  Map<int, double> get monthlyExpense {
    final Map<int, double> data = {};

    for (final t in transactions) {
      if (t.type == TransactionType.expense) {
        data.update(
          t.dateTime.month,
          (value) => value + t.amount,
          ifAbsent: () => t.amount,
        );
      }
    }

    return data;
  }

  Map<int, double> get monthlySavings {
    final Map<int, double> savings = {};

    for (int month = 1; month <= 12; month++) {
      final incomeValue = monthlyIncome[month] ?? 0;
      final expenseValue = monthlyExpense[month] ?? 0;

      savings[month] = incomeValue - expenseValue;
    }

    return savings;
  }

  // Delete all transactions belonging to the current user.
  Future<void> clearAllTransactions() async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('Please log in first.');
    }

    final snapshot = await _userTransactions(user.uid).get();

    // Firestore batches allow up to 500 operations.
    for (var i = 0; i < snapshot.docs.length; i += 500) {
      final batch = _firestore.batch();
      final end = (i + 500 < snapshot.docs.length)
          ? i + 500
          : snapshot.docs.length;

      for (final doc in snapshot.docs.sublist(i, end)) {
        batch.delete(doc.reference);
      }

      await batch.commit();
    }

    if (_auth.currentUser?.uid != user.uid) return;

    _transactions.clear();
    notifyListeners();
  }

  bool get isEmpty => transactions.isEmpty;

  @override
  void dispose() {
    _authSubscription.cancel();
    super.dispose();
  }
}
