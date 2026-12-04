import 'reports/reports_screen.dart';

import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../services/category_service.dart';
import 'dashboard_tab.dart';
import 'transactions/add_edit_transaction_screen.dart';
import 'transactions/transaction_list_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;
  static const _titles = ['Home', 'Transactions', 'Budgets', 'Reports', 'More'];

  @override
  void initState() {
    super.initState();
    CategoryService().ensureDefaults();
  }

  void _openAdd() {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const AddEditTransactionScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      DashboardTab(onSeeAll: () => setState(() => _index = 1)),
      const TransactionListScreen(),
      const _ComingSoon('Budgets (Sprint 4)'),
      const ReportsScreen(),
      const _ComingSoon('More'),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_index]),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: AuthService().signOut,
          ),
        ],
      ),
      body: pages[_index],
      floatingActionButton: _index <= 1
          ? FloatingActionButton.extended(
              onPressed: _openAdd,
              icon: const Icon(Icons.add),
              label: const Text('Add Transaction'),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Home'),
          NavigationDestination(
            icon: Icon(Icons.list_alt),
            label: 'Transactions',
          ),
          NavigationDestination(
            icon: Icon(Icons.savings_outlined),
            label: 'Budgets',
          ),
          NavigationDestination(
            icon: Icon(Icons.pie_chart_outline),
            label: 'Reports',
          ),
          NavigationDestination(icon: Icon(Icons.more_horiz), label: 'More'),
        ],
      ),
    );
  }
}

class _ComingSoon extends StatelessWidget {
  final String label;
  const _ComingSoon(this.label);

  @override
  Widget build(BuildContext context) => Center(child: Text(label));
}
