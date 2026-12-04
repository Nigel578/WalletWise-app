import 'package:flutter/material.dart';

import '../../models/category_model.dart';
import '../../models/transaction_model.dart';
import '../../services/category_service.dart';
import '../../services/transaction_service.dart';
import '../../utils/format.dart';
import '../../widgets/transaction_tile.dart';
import 'transaction_details_screen.dart';

class TransactionListScreen extends StatefulWidget {
  const TransactionListScreen({super.key});

  @override
  State<TransactionListScreen> createState() => _TransactionListScreenState();
}

class _TransactionListScreenState extends State<TransactionListScreen> {
  String _query = '';
  String? _categoryId;
  DateTimeRange? _range;

  bool get _filtering => _categoryId != null || _range != null;

  Future<void> _openFilter(List<CategoryModel> cats) async {
    String? tmpCat = _categoryId;
    DateTimeRange? tmpRange = _range;
    final apply = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: const Text('Filter'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String?>(
                initialValue: tmpCat,
                decoration: const InputDecoration(labelText: 'Category'),
                items: [
                  const DropdownMenuItem<String?>(
                    value: null,
                    child: Text('All categories'),
                  ),
                  for (final c in cats)
                    DropdownMenuItem<String?>(value: c.id, child: Text(c.name)),
                ],
                onChanged: (v) => setLocal(() => tmpCat = v),
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                icon: const Icon(Icons.date_range),
                label: Text(
                  tmpRange == null
                      ? 'Any date'
                      : '${shortDate(tmpRange!.start)} - ${shortDate(tmpRange!.end)}',
                ),
                onPressed: () async {
                  final r = await showDateRangePicker(
                    context: ctx,
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2100),
                    initialDateRange: tmpRange,
                  );
                  if (r != null) setLocal(() => tmpRange = r);
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                tmpCat = null;
                tmpRange = null;
                Navigator.pop(ctx, true);
              },
              child: const Text('Clear'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Apply'),
            ),
          ],
        ),
      ),
    );
    if (apply == true) {
      setState(() {
        _categoryId = tmpCat;
        _range = tmpRange;
      });
    }
  }

  List<dynamic> _buildItems(
    List<TransactionModel> txs,
    Map<String, CategoryModel> cats,
  ) {
    final q = _query.trim().toLowerCase();
    final filtered = txs.where((t) {
      if (_categoryId != null && t.categoryId != _categoryId) return false;
      if (_range != null) {
        final day = DateTime(t.date.year, t.date.month, t.date.day);
        final s = DateTime(
          _range!.start.year,
          _range!.start.month,
          _range!.start.day,
        );
        final e = DateTime(
          _range!.end.year,
          _range!.end.month,
          _range!.end.day,
        );
        if (day.isBefore(s) || day.isAfter(e)) return false;
      }
      if (q.isNotEmpty) {
        final catName = cats[t.categoryId]?.name.toLowerCase() ?? '';
        if (!t.note.toLowerCase().contains(q) && !catName.contains(q)) {
          return false;
        }
      }
      return true;
    }).toList();

    final items = <dynamic>[];
    String? lastDay;
    for (final t in filtered) {
      final label = dayLabel(t.date);
      if (label != lastDay) {
        items.add(label);
        lastDay = label;
      }
      items.add(t);
    }
    return items;
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<CategoryModel>>(
      stream: CategoryService().watch(),
      builder: (context, catSnap) {
        final catList = catSnap.data ?? <CategoryModel>[];
        final cats = {for (final c in catList) c.id: c};
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      decoration: const InputDecoration(
                        hintText: 'Search transactions',
                        prefixIcon: Icon(Icons.search),
                      ),
                      onChanged: (v) => setState(() => _query = v),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filledTonal(
                    onPressed: () => _openFilter(catList),
                    icon: Icon(
                      _filtering ? Icons.filter_alt : Icons.filter_alt_outlined,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: StreamBuilder<List<TransactionModel>>(
                stream: TransactionService().watch(),
                builder: (context, snap) {
                  if (snap.hasError) {
                    return Center(child: Text('Error: ${snap.error}'));
                  }
                  if (!snap.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final items = _buildItems(snap.data!, cats);
                  if (items.isEmpty) {
                    return const Center(child: Text('No transactions found.'));
                  }
                  return ListView.builder(
                    padding: const EdgeInsets.only(bottom: 90),
                    itemCount: items.length,
                    itemBuilder: (context, i) {
                      final item = items[i];
                      if (item is String) {
                        return Padding(
                          padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                          child: Text(
                            item,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              color: Colors.black54,
                            ),
                          ),
                        );
                      }
                      final t = item as TransactionModel;
                      return TransactionTile(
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
                      );
                    },
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}
