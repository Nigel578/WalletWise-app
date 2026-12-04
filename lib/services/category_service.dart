import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/category_model.dart';

class CategoryService {
  final _col = FirebaseFirestore.instance.collection('categories');
  String get _uid => FirebaseAuth.instance.currentUser!.uid;

  static const _defaults = [
    {
      'name': 'Food',
      'type': 'expense',
      'icon': 'restaurant',
      'color': 0xFFF59E0B,
    },
    {
      'name': 'Transport',
      'type': 'expense',
      'icon': 'directions_bus',
      'color': 0xFF2563EB,
    },
    {
      'name': 'Shopping',
      'type': 'expense',
      'icon': 'shopping_bag',
      'color': 0xFFDB2777,
    },
    {
      'name': 'Bills',
      'type': 'expense',
      'icon': 'receipt_long',
      'color': 0xFFDC2626,
    },
    {
      'name': 'Entertainment',
      'type': 'expense',
      'icon': 'movie',
      'color': 0xFF7C3AED,
    },
    {
      'name': 'Salary',
      'type': 'income',
      'icon': 'payments',
      'color': 0xFF16A34A,
    },
  ];

  Stream<List<CategoryModel>> watch() {
    return _col.where('userId', isEqualTo: _uid).snapshots().map((s) {
      final list = s.docs.map(CategoryModel.fromDoc).toList();
      list.sort((a, b) => a.name.compareTo(b.name));
      return list;
    });
  }

  /// Creates the default categories once for a new user.
  Future<void> ensureDefaults() async {
    final existing = await _col.where('userId', isEqualTo: _uid).limit(1).get();
    if (existing.docs.isNotEmpty) return;
    final batch = FirebaseFirestore.instance.batch();
    for (final d in _defaults) {
      batch.set(_col.doc(), {...d, 'userId': _uid, 'isDefault': true});
    }
    await batch.commit();
  }
}
