import 'package:flutter/material.dart';
import '../../core/date_rules.dart';

class AddExpenseScreen extends StatefulWidget {
  const AddExpenseScreen({super.key});
  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  DateTime expenseDate = DateRules.dateOnly(DateTime.now());
  String? error;

  Future<void> pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: expenseDate,
      firstDate: DateRules.dateOnly(now).subtract(const Duration(days: 1)),
      lastDate: DateRules.dateOnly(now),
    );
    if (picked == null) return;
    if (!DateRules.canStationUserAdd(picked)) {
      setState(() => error = 'Only today and yesterday expenses are allowed.');
      return;
    }
    setState(() { expenseDate = picked; error = null; });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Expense')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Expense Date', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              OutlinedButton.icon(onPressed: pickDate, icon: const Icon(Icons.calendar_today), label: Text(DateRules.yyyyMmDd(expenseDate))),
              if (error != null) Text(error!, style: const TextStyle(color: Colors.red)),
              const SizedBox(height: 20),
              const Text('Next step: connect this screen to the dynamic Excel-based categories in Firestore.'),
            ]),
          ),
        ),
      ),
    );
  }
}
