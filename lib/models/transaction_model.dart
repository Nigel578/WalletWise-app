import 'package:cloud_firestore/cloud_firestore.dart';

class TransactionModel {
  final String id;
  final String userId;
  final String type; // 'income' or 'expense'
  final double amount;
  final String categoryId;
  final DateTime date;
  final String note;

  TransactionModel({
    required this.id,
    required this.userId,
    required this.type,
    required this.amount,
    required this.categoryId,
    required this.date,
    required this.note,
  });

  bool get isExpense => type == 'expense';

  factory TransactionModel.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data()!;
    return TransactionModel(
      id: doc.id,
      userId: d['userId'] ?? '',
      type: d['type'] ?? 'expense',
      amount: (d['amount'] as num?)?.toDouble() ?? 0,
      categoryId: d['categoryId'] ?? '',
      date: (d['date'] as Timestamp).toDate(),
      note: d['note'] ?? '',
    );
  }
}
