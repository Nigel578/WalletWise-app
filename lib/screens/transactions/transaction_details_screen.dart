import 'package:flutter/material.dart';

import '../../models/category_model.dart';
import '../../models/transaction_model.dart';
import '../../services/transaction_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/format.dart';
import 'add_edit_transaction_screen.dart';

class TransactionDetailsScreen extends StatelessWidget {
  final TransactionModel tx;
  final CategoryModel? category;
  const TransactionDetailsScreen({super.key, required this.tx, this.category});

  Future<void> _confirmDelete(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete transaction?'),
        content: Text(
          'This will delete "${tx.note.isNotEmpty ? tx.note : category?.name ?? 'transaction'}" '
          '(${money(tx.amount)}). This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(
              'Delete Transaction',
              style: TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await TransactionService().delete(tx.id);
    if (context.mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final color = tx.isExpense ? AppColors.error : AppColors.success;
    return Scaffold(
      appBar: AppBar(title: const Text('Transaction Details')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Text(
                '${tx.isExpense ? '-' : '+'}${money(tx.amount)}',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ),
            const SizedBox(height: 24),
            Card(
              child: Column(
                children: [
                  _Row('Type', tx.isExpense ? 'Expense' : 'Income'),
                  _Row('Category', category?.name ?? 'Uncategorised'),
                  _Row('Date', dayLabel(tx.date)),
                  _Row('Note', tx.note.isEmpty ? '-' : tx.note),
                ],
              ),
            ),
            const Spacer(),
            ElevatedButton(
              onPressed: () async {
                await Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => AddEditTransactionScreen(existing: tx),
                  ),
                );
                if (context.mounted) Navigator.of(context).pop();
              },
              child: const Text('Edit'),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
                foregroundColor: AppColors.error,
              ),
              onPressed: () => _confirmDelete(context),
              child: const Text('Delete'),
            ),
          ],
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  final String label;
  final String value;
  const _Row(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(
        label,
        style: const TextStyle(color: AppColors.secondaryText, fontSize: 13),
      ),
      subtitle: Text(
        value,
        style: const TextStyle(fontSize: 16, color: AppColors.text),
      ),
    );
  }
}
