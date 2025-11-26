import 'package:flutter/material.dart';

void main() {
  runApp(const ExpenseSnapshotApp());
}

/// Root of the app
class ExpenseSnapshotApp extends StatelessWidget {
  const ExpenseSnapshotApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Expense Snapshot',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.teal,
        ),
        scaffoldBackgroundColor: const Color(0xFFF5F5F5),
      ),
      home: const ExpenseHomeScreen(),
    );
  }
}

/// Simple model for an expense (hardcoded for Sprint 1)
class ExpenseItem {
  final String title;
  final String category;
  final double amount;
  final String date; // simple string for Sprint 1

  ExpenseItem({
    required this.title,
    required this.category,
    required this.amount,
    required this.date,
  });
}

/// Home screen displaying a list of expenses
class ExpenseHomeScreen extends StatelessWidget {
  const ExpenseHomeScreen({super.key});

  // Hardcoded data for Sprint 1
  List<ExpenseItem> get _dummyExpenses => [
    ExpenseItem(
      title: 'Groceries',
      category: 'Food',
      amount: 42.75,
      date: 'Nov 10',
    ),
    ExpenseItem(
      title: 'Spotify Subscription',
      category: 'Entertainment',
      amount: 9.99,
      date: 'Nov 11',
    ),
    ExpenseItem(
      title: 'Gas',
      category: 'Transportation',
      amount: 28.50,
      date: 'Nov 12',
    ),
    ExpenseItem(
      title: 'Coffee with friend',
      category: 'Food',
      amount: 6.25,
      date: 'Nov 13',
    ),
    ExpenseItem(
      title: 'Phone bill',
      category: 'Utilities',
      amount: 55.00,
      date: 'Nov 14',
    ),
  ];

  double _calculateTotal(List<ExpenseItem> expenses) {
    return expenses.fold(0.0, (sum, e) => sum + e.amount);
  }

  @override
  Widget build(BuildContext context) {
    final expenses = _dummyExpenses;
    final total = _calculateTotal(expenses);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Expense Snapshot'),
        centerTitle: true,
        elevation: 2,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SummaryHeader(totalAmount: total, expenseCount: expenses.length),
            const SizedBox(height: 16),
            Expanded(
              child: ListView.builder(
                itemCount: expenses.length,
                itemBuilder: (context, index) {
                  final expense = expenses[index];
                  return ExpenseCard(expense: expense);
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Sprint 1: Just feedback; real add logic comes in later sprints
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Add expense feature coming in Sprint 2!'),
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}

/// Top summary header
class SummaryHeader extends StatelessWidget {
  final double totalAmount;
  final int expenseCount;

  const SummaryHeader({
    super.key,
    required this.totalAmount,
    required this.expenseCount,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            const Icon(Icons.account_balance_wallet, size: 32),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'This Week\'s Snapshot',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$expenseCount expenses • \$${totalAmount.toStringAsFixed(2)} total',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Card widget for each ExpenseItem
class ExpenseCard extends StatelessWidget {
  final ExpenseItem expense;

  const ExpenseCard({super.key, required this.expense});

  IconData _categoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'food':
        return Icons.fastfood;
      case 'entertainment':
        return Icons.movie;
      case 'transportation':
        return Icons.directions_car;
      case 'utilities':
        return Icons.lightbulb;
      default:
        return Icons.receipt_long;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        leading: CircleAvatar(
          child: Icon(_categoryIcon(expense.category)),
        ),
        title: Text(
          expense.title,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text('${expense.category} • ${expense.date}'),
        trailing: Text(
          '\$${expense.amount.toStringAsFixed(2)}',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
