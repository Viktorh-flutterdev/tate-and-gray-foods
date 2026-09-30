import 'package:cloud_firestore/cloud_firestore.dart';

enum TransactionType { credit, debit }

class AppTransaction {
  final String id;
  final TransactionType type;
  final double amount;
  final String description;
  final DateTime createdAt;

  const AppTransaction({
    required this.id,
    required this.type,
    required this.amount,
    required this.description,
    required this.createdAt,
  });

  factory AppTransaction.fromMap(String id, Map<String, dynamic> map) {
    return AppTransaction(
      id: id,
      type: map['type'] == 'credit' ? TransactionType.credit : TransactionType.debit,
      amount: (map['amount'] ?? 0).toDouble(),
      description: map['description'] ?? '',
      createdAt: (map['createdAt'] as Timestamp).toDate(),
    );
  }
}