
import 'package:hive/hive.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

part 'transaction_model.g.dart';

@HiveType(typeId: 0)
enum TransactionType {
  @HiveField(0)
  income,

  @HiveField(1)
  expense,
}

@HiveType(typeId: 1)
class TransactionModel extends HiveObject {
  @HiveField(0)
  final double amount;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final String category;

  @HiveField(3)
  final String description;

  @HiveField(4)
  final DateTime dateTime;

  @HiveField(5)
  final TransactionType type;

  // Firestore document ID. Not stored in Hive.
  final String? firestoreId;

  TransactionModel({
    required this.amount,
    required this.title,
    required this.category,
    required this.description,
    required this.dateTime,
    required this.type,
    this.firestoreId,
  });

  // Convert transaction into Firestore data.
  Map<String, dynamic> toFirestore() {
    return {
      'amount': amount,
      'title': title,
      'category': category,
      'description': description,
      'dateTime': Timestamp.fromDate(dateTime),
      'type': type.name,
    };
  }

  // Convert Firestore document into transaction.
  factory TransactionModel.fromFirestore(
    String documentId,
    Map<String, dynamic> data,
  ) {
    final timestamp = data['dateTime'] as Timestamp;

    return TransactionModel(
      firestoreId: documentId,
      amount: (data['amount'] as num).toDouble(),
      title: data['title'] as String? ?? '',
      category: data['category'] as String? ?? '',
      description: data['description'] as String? ?? '',
      dateTime: timestamp.toDate(),
      type: data['type'] == 'income'
          ? TransactionType.income
          : TransactionType.expense,
    );
  }
}
