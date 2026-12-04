import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/transaction_model.dart';

class TransactionService {
  final _col = FirebaseFirestore.instance.collection('transactions');
  String get _uid => FirebaseAuth.instance.currentUser!.uid;

  Stream<List<TransactionModel>> watch() {
    return _col.where('userId', isEqualTo: _uid).snapshots().map((s) {
      final list = s.docs.map(TransactionModel.fromDoc).toList();
      list.sort((a, b) => b.date.compareTo(a.date)); // newest first
      return list;
    });
  }

  Future<void> add({
    required String type,
    required double amount,
    required String categoryId,
    required DateTime date,
    required String note,
  }) {
    return _col.add({
      'userId': _uid,
      'type': type,
      'amount': amount,
      'categoryId': categoryId,
      'date': Timestamp.fromDate(date),
      'note': note,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> update(
    String id, {
    required String type,
    required double amount,
    required String categoryId,
    required DateTime date,
    required String note,
  }) {
    return _col.doc(id).update({
      'type': type,
      'amount': amount,
      'categoryId': categoryId,
      'date': Timestamp.fromDate(date),
      'note': note,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> delete(String id) => _col.doc(id).delete();
}
