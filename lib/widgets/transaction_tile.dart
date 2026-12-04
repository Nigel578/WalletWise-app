import 'package:flutter/material.dart';

import '../models/category_model.dart';
import '../models/transaction_model.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';

class TransactionTile extends StatelessWidget {
  final TransactionModel tx;
  final CategoryModel? category;
  final VoidCallback onTap;

  const TransactionTile({
    super.key,
    required this.tx,
    required this.category,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = category?.colorValue ?? AppColors.secondaryText;
    final name = category?.name ?? 'Uncategorised';
    return ListTile(
      onTap: onTap,
      leading: CircleAvatar(
        backgroundColor: color.withValues(alpha: 0.15),
        child: Icon(category?.iconData ?? Icons.category, color: color),
      ),
      title: Text(tx.note.isNotEmpty ? tx.note : name),
      subtitle: Text('$name • ${shortDate(tx.date)}'),
      trailing: Text(
        '${tx.isExpense ? '-' : '+'}${money(tx.amount)}',
        style: TextStyle(
          fontWeight: FontWeight.w600,
          color: tx.isExpense ? AppColors.error : AppColors.success,
        ),
      ),
    );
  }
}
