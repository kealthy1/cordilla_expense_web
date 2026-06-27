import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../../widgets/kpi_card.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final db = FirebaseFirestore.instance;
    return Scaffold(
      appBar: AppBar(title: const Text('Admin Dashboard')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: db.collection('expenses').snapshots(),
          builder: (context, snap) {
            final docs = snap.data?.docs ?? [];
            final total = docs.fold<num>(0, (s, d) => s + ((d.data()['amount'] ?? 0) as num));
            final stations = <String, num>{};
            final categories = <String, num>{};
            for (final d in docs) {
              final x = d.data();
              final amt = (x['amount'] ?? 0) as num;
              stations[x['stationName'] ?? 'Unknown'] = (stations[x['stationName'] ?? 'Unknown'] ?? 0) + amt;
              categories[x['categoryName'] ?? 'Unknown'] = (categories[x['categoryName'] ?? 'Unknown'] ?? 0) + amt;
            }
            return ListView(children: [
              Wrap(spacing: 16, runSpacing: 16, children: [
                SizedBox(width: 260, child: KpiCard(title: 'Overall Expense', value: '₹ ${total.toStringAsFixed(2)}', icon: Icons.payments)),
                SizedBox(width: 260, child: KpiCard(title: 'Entries', value: docs.length.toString(), icon: Icons.receipt_long)),
                SizedBox(width: 260, child: KpiCard(title: 'Stations', value: stations.length.toString(), icon: Icons.location_city)),
                SizedBox(width: 260, child: KpiCard(title: 'Categories', value: categories.length.toString(), icon: Icons.category)),
              ]),
              const SizedBox(height: 24),
              Text('Station-wise Expense', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              Card(child: DataTable(columns: const [DataColumn(label: Text('Station')), DataColumn(label: Text('Amount'))], rows: stations.entries.map((e) => DataRow(cells: [DataCell(Text(e.key)), DataCell(Text('₹ ${e.value.toStringAsFixed(2)}'))])).toList())),
              const SizedBox(height: 24),
              Text('Category-wise Expense', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              Card(child: DataTable(columns: const [DataColumn(label: Text('Category')), DataColumn(label: Text('Amount'))], rows: categories.entries.map((e) => DataRow(cells: [DataCell(Text(e.key)), DataCell(Text('₹ ${e.value.toStringAsFixed(2)}'))])).toList())),
            ]);
          },
        ),
      ),
    );
  }
}
