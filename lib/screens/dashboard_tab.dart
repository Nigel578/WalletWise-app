import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../models/category_model.dart';
import '../models/transaction_model.dart';
import '../services/category_service.dart';
import '../services/transaction_service.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../widgets/transaction_tile.dart';
import 'transactions/transaction_details_screen.dart';

class DashboardTab extends StatelessWidget {
  final VoidCallback onSeeAll;
  const DashboardTab({super.key, required this.onSeeAll});

  @override
  Widget build(BuildContext context) {
    final name = FirebaseAuth.instance.currentUser?.displayName ?? '';
    final now = DateTime.now();

    return StreamBuilder<List<CategoryModel>>(
      stream: CategoryService().watch(),
      builder: (context, catSnap) {
        final cats = {
          for (final c in catSnap.data ?? <CategoryModel>[]) c.id: c,
        };
        return StreamBuilder<List<TransactionModel>>(
          stream: TransactionService().watch(),
          builder: (context, snap) {
            if (!snap.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            final txs = snap.data!;
            double balance = 0, income = 0, expense = 0;
            for (final t in txs) {
              balance += t.isExpense ? -t.amount : t.amount;
              if (t.date.year == now.year && t.date.month == now.month) {
                if (t.isExpense) {
                  expense += t.amount;
                } else {
                  income += t.amount;
                }
              }
            }
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  'Hello, $name',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Total balance',
                        style: TextStyle(color: Colors.white70),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        money(balance),
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _SummaryCard(
                        'Income (month)',
                        income,
                        AppColors.success,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _SummaryCard(
                        'Expense (month)',
                        expense,
                        AppColors.error,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Recent transactions',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    TextButton(
                      onPressed: onSeeAll,
                      child: const Text('See all'),
                    ),
                  ],
                ),
                if (txs.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(child: Text('No transactions yet.')),
                  ),
                for (final t in txs.take(5))
                  TransactionTile(
                    tx: t,
                    category: cats[t.categoryId],
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => TransactionDetailsScreen(
                          tx: t,
                          category: cats[t.categoryId],
                        ),
                      ),
                    ),
                  ),
                const SizedBox(height: 80),
              ],
            );
          },
        );
      },
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String label;
  final double value;
  final Color color;
  const _SummaryCard(this.label, this.value, this.color);

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.secondaryText,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              money(value),
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
