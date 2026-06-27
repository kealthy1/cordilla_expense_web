import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../widgets/kpi_card.dart';

class StationDashboardScreen extends StatelessWidget {
  const StationDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Station Dashboard')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.go('/station/add-expense'),
        icon: const Icon(Icons.add),
        label: const Text('Add Expense'),
      ),
      body: const Padding(
        padding: EdgeInsets.all(20),
        child: Wrap(spacing: 16, runSpacing: 16, children: [
          SizedBox(width: 260, child: KpiCard(title: 'Today', value: '₹ 0.00', icon: Icons.today)),
          SizedBox(width: 260, child: KpiCard(title: 'Yesterday', value: '₹ 0.00', icon: Icons.history)),
          SizedBox(width: 260, child: KpiCard(title: 'This Week', value: '₹ 0.00', icon: Icons.calendar_view_week)),
          SizedBox(width: 260, child: KpiCard(title: 'This Month', value: '₹ 0.00', icon: Icons.calendar_month)),
        ]),
      ),
    );
  }
}
