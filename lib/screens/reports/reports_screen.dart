import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../models/category_model.dart';
import '../../models/transaction_model.dart';
import '../../services/category_service.dart';
import '../../services/transaction_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/format.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  bool _showTrend = false;
  late DateTime _month;
  int? _touched;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _month = DateTime(now.year, now.month);
  }

  bool get _isCurrentMonth {
    final now = DateTime.now();
    return _month.year == now.year && _month.month == now.month;
  }

  @override
  Widget build(BuildContext context) {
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
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                SegmentedButton<bool>(
                  segments: const [
                    ButtonSegment(value: false, label: Text('By category')),
                    ButtonSegment(value: true, label: Text('Monthly trend')),
                  ],
                  selected: {_showTrend},
                  onSelectionChanged: (s) =>
                      setState(() => _showTrend = s.first),
                ),
                const SizedBox(height: 16),
                if (_showTrend) _trend(txs) else _categoryReport(txs, cats),
              ],
            );
          },
        );
      },
    );
  }

  // ---------- US-11: pie chart by category ----------

  Widget _categoryReport(
    List<TransactionModel> txs,
    Map<String, CategoryModel> cats,
  ) {
    final monthTx = txs
        .where(
          (t) => t.date.year == _month.year && t.date.month == _month.month,
        )
        .toList();

    double income = 0, expense = 0;
    final byCat = <String, double>{};
    for (final t in monthTx) {
      if (t.isExpense) {
        expense += t.amount;
        byCat[t.categoryId] = (byCat[t.categoryId] ?? 0) + t.amount;
      } else {
        income += t.amount;
      }
    }

    // Categories with no spending are excluded.
    final entries = byCat.entries.where((e) => e.value > 0).toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    int? touched = _touched;
    if (touched != null && touched >= entries.length) touched = null;

    Color colorOf(String id) => cats[id]?.colorValue ?? AppColors.secondaryText;
    String nameOf(String id) => cats[id]?.name ?? 'Uncategorised';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            IconButton(
              icon: const Icon(Icons.chevron_left),
              onPressed: () => setState(() {
                _month = DateTime(_month.year, _month.month - 1);
                _touched = null;
              }),
            ),
            Text(
              DateFormat('MMMM yyyy').format(_month),
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            IconButton(
              icon: const Icon(Icons.chevron_right),
              onPressed: _isCurrentMonth
                  ? null
                  : () => setState(() {
                      _month = DateTime(_month.year, _month.month + 1);
                      _touched = null;
                    }),
            ),
          ],
        ),
        Row(
          children: [
            Expanded(child: _MiniStat('Income', income, AppColors.success)),
            const SizedBox(width: 8),
            Expanded(child: _MiniStat('Expenses', expense, AppColors.error)),
            const SizedBox(width: 8),
            Expanded(
              child: _MiniStat(
                'Net savings',
                income - expense,
                income - expense >= 0 ? AppColors.primary : AppColors.error,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (entries.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 60),
            child: Center(child: Text('No expenses this month.')),
          )
        else ...[
          SizedBox(
            height: 240,
            child: PieChart(
              PieChartData(
                sectionsSpace: 2,
                centerSpaceRadius: 40,
                sections: [
                  for (var i = 0; i < entries.length; i++)
                    PieChartSectionData(
                      value: entries[i].value,
                      color: colorOf(entries[i].key),
                      radius: touched == i ? 84 : 72,
                      title: (entries[i].value / expense) >= 0.08
                          ? '${(entries[i].value / expense * 100).round()}%'
                          : '',
                      titleStyle: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                ],
                pieTouchData: PieTouchData(
                  touchCallback: (event, response) {
                    if (event is! FlTapUpEvent) return;
                    final i = response?.touchedSection?.touchedSectionIndex;
                    setState(() => _touched = (i == null || i < 0) ? null : i);
                  },
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          if (touched != null)
            Card(
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: colorOf(entries[touched].key),
                  radius: 8,
                ),
                title: Text(nameOf(entries[touched].key)),
                subtitle: Text(
                  '${money(entries[touched].value)} • '
                  '${(entries[touched].value / expense * 100).toStringAsFixed(1)}% of spending',
                ),
              ),
            )
          else
            const Center(
              child: Text(
                'Tap a slice to see the exact amount.',
                style: TextStyle(color: AppColors.secondaryText),
              ),
            ),
          const SizedBox(height: 8),
          for (final e in entries)
            ListTile(
              dense: true,
              leading: CircleAvatar(backgroundColor: colorOf(e.key), radius: 7),
              title: Text(nameOf(e.key)),
              trailing: Text(
                '${money(e.value)}  (${(e.value / expense * 100).round()}%)',
              ),
            ),
        ],
      ],
    );
  }

  // ---------- US-12: 6-month income vs expense trend ----------

  Widget _trend(List<TransactionModel> txs) {
    final now = DateTime.now();
    final months = List.generate(
      6,
      (i) => DateTime(now.year, now.month - 5 + i),
    );
    final income = List<double>.filled(6, 0);
    final expense = List<double>.filled(6, 0);

    for (final t in txs) {
      for (var i = 0; i < 6; i++) {
        if (t.date.year == months[i].year && t.date.month == months[i].month) {
          if (t.isExpense) {
            expense[i] += t.amount;
          } else {
            income[i] += t.amount;
          }
        }
      }
    }

    final maxVal = [...income, ...expense].reduce((a, b) => a > b ? a : b);
    final maxY = maxVal <= 0 ? 100.0 : maxVal * 1.25;

    String compact(double v) =>
        v >= 1000 ? '${(v / 1000).toStringAsFixed(1)}k' : v.toStringAsFixed(0);

    LineChartBarData line(List<double> values, Color color) => LineChartBarData(
      spots: [for (var i = 0; i < 6; i++) FlSpot(i.toDouble(), values[i])],
      color: color,
      barWidth: 3,
      isCurved: false,
      dotData: const FlDotData(show: true),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Income vs expenses, last 6 months',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 12),
        const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _LegendDot(AppColors.success, 'Income'),
            SizedBox(width: 20),
            _LegendDot(AppColors.error, 'Expenses'),
          ],
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 280,
          child: LineChart(
            LineChartData(
              minX: 0,
              maxX: 5,
              minY: 0,
              maxY: maxY,
              gridData: const FlGridData(show: true, drawVerticalLine: false),
              borderData: FlBorderData(show: false),
              titlesData: FlTitlesData(
                topTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                rightTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 44,
                    getTitlesWidget: (value, meta) => SideTitleWidget(
                      meta: meta,
                      child: Text(
                        compact(value),
                        style: const TextStyle(fontSize: 11),
                      ),
                    ),
                  ),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    interval: 1,
                    getTitlesWidget: (value, meta) {
                      final i = value.toInt();
                      if (i < 0 || i > 5 || value != i.toDouble()) {
                        return const SizedBox.shrink();
                      }
                      return SideTitleWidget(
                        meta: meta,
                        child: Text(
                          DateFormat('MMM').format(months[i]),
                          style: const TextStyle(fontSize: 11),
                        ),
                      );
                    },
                  ),
                ),
              ),
              lineBarsData: [
                line(income, AppColors.success),
                line(expense, AppColors.error),
              ],
              lineTouchData: LineTouchData(
                touchTooltipData: LineTouchTooltipData(
                  getTooltipColor: (_) => Colors.black87,
                  getTooltipItems: (spots) => [
                    for (final s in spots)
                      LineTooltipItem(
                        '${DateFormat('MMM yyyy').format(months[s.x.toInt()])}\n'
                        '${s.barIndex == 0 ? 'Income' : 'Expenses'}: ${money(s.y)}',
                        const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        const Center(
          child: Text(
            'Tap a point to see the exact total.',
            style: TextStyle(color: AppColors.secondaryText),
          ),
        ),
      ],
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String label;
  final double value;
  final Color color;
  const _MiniStat(this.label, this.value, this.color);

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
        child: Column(
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.secondaryText,
              ),
            ),
            const SizedBox(height: 4),
            FittedBox(
              child: Text(
                money(value),
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;
  const _LegendDot(this.color, this.label);

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        CircleAvatar(radius: 6, backgroundColor: color),
        const SizedBox(width: 6),
        Text(label),
      ],
    );
  }
}
