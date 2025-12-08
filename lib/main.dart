import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

// IMPORTANT: You must configure Firebase for this app to work.
// 1. Create a Firebase project at https://console.firebase.google.com/
// 2. Add an Android and/or iOS app to your Firebase project.
// 3. Follow the setup instructions, including adding the google-services.json (for Android)
//    and GoogleService-Info.plist (for iOS) files.
// 4. Run `flutterfire configure` in your terminal to generate `firebase_options.dart`.
// 5. Ensure you have a `lib/firebase_options.dart` file in your project.

// import 'firebase_options.dart'; // TODO: Uncomment after running `flutterfire configure`

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    // TODO: Uncomment after running `flutterfire configure`
    // options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const ExpenseSnapshotApp());
}

final firestoreService = FirestoreService();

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

/// Service to interact with Firestore
class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Stream<List<ExpenseItem>> getExpenses() {
    return _db.collection('expenses').orderBy('date', descending: true).snapshots().map(
          (snapshot) => snapshot.docs.map((doc) => ExpenseItem.fromFirestore(doc)).toList(),
        );
  }

  Future<void> addExpense(ExpenseItem expense) {
    return _db.collection('expenses').add(expense.toFirestore());
  }
}

/// Simple model for an expense
class ExpenseItem {
  final String? id;
  final String title;
  final String category;
  final double amount;
  final DateTime date;

  ExpenseItem({
    this.id,
    required this.title,
    required this.category,
    required this.amount,
    required this.date,
  });

  factory ExpenseItem.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ExpenseItem(
      id: doc.id,
      title: data['title'],
      category: data['category'],
      amount: (data['amount'] as num).toDouble(),
      date: (data['date'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'title': title,
      'category': category,
      'amount': amount,
      'date': Timestamp.fromDate(date),
    };
  }
}

/// Home screen displaying a list of expenses
class ExpenseHomeScreen extends StatefulWidget {
  const ExpenseHomeScreen({super.key});

  @override
  State<ExpenseHomeScreen> createState() => _ExpenseHomeScreenState();
}

class _ExpenseHomeScreenState extends State<ExpenseHomeScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Expense Snapshot'),
        centerTitle: true,
        elevation: 2,
      ),
      body: StreamBuilder<List<ExpenseItem>>(
        stream: firestoreService.getExpenses(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            // Provide a more informative error message
            print(snapshot.error); // Log the error for debugging
            return const Center(
              child: Text(
                'Something went wrong. Ensure you have configured Firebase correctly.',
                textAlign: TextAlign.center,
              ),
            );
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            final total = 0.0;
            final expenses = <ExpenseItem>[];
             return Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SummaryHeader(totalAmount: total, expenseCount: expenses.length),
                  const SizedBox(height: 16),
                  const Expanded(
                    child: Center(child: Text('No expenses yet. Add one!')),
                  ),
                ],
              ),
            );
          }

          final expenses = snapshot.data!;
          final total = expenses.fold(0.0, (sum, e) => sum + e.amount);

          return Padding(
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
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // For now, adds a dummy expense. In a real app, this would open a form.
          final newExpense = ExpenseItem(
            title: 'New Purchase',
            category: 'Other',
            amount: 15.99,
            date: DateTime.now(),
          );
          firestoreService.addExpense(newExpense);

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Added a new dummy expense!'),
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
    // Using intl package for date formatting
    final formattedDate = DateFormat.yMMMd().format(expense.date);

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
        subtitle: Text('${expense.category} • $formattedDate'),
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
