import 'package:flutter/material.dart';

import '../models/expense.dart';
import '../services/local_storage_service.dart';
import '../widgets/expense_card.dart';
import '../widgets/summary_card.dart';
import 'add_expense_screen.dart';
import 'expense_details_screen.dart';
import 'login_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  List<Expense> _expenses = [];

  @override
  void initState() {
    super.initState();
    _loadExpenses();
  }

  void _loadExpenses() {
    setState(() {
      _expenses = LocalStorageService.instance.getExpensesForCurrentUser();
    });
  }

  double get _todayTotal {
    final now = DateTime.now();
    return _expenses
        .where(
          (expense) =>
              expense.date.year == now.year &&
              expense.date.month == now.month &&
              expense.date.day == now.day,
        )
        .fold(0, (total, expense) => total + expense.amount);
  }

  double get _overallTotal {
    return _expenses.fold(0, (total, expense) => total + expense.amount);
  }

  Future<void> _openAddExpense() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AddExpenseScreen()),
    );
    _loadExpenses();
  }

  Future<void> _deleteExpense(Expense expense) async {
    await LocalStorageService.instance.deleteExpense(expense.id);
    _loadExpenses();
  }

  Future<void> _logout() async {
    await LocalStorageService.instance.logout();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = LocalStorageService.instance.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Daily Expense Track'),
        actions: [
          IconButton(
            tooltip: 'Logout',
            icon: const Icon(Icons.logout),
            onPressed: _logout,
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Welcome, ${user?.name ?? 'Student'}!',
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  SummaryCard(
                    title: 'Today',
                    amount: _todayTotal,
                    icon: Icons.today,
                    color: Colors.teal,
                  ),
                  const SizedBox(width: 10),
                  SummaryCard(
                    title: 'Overall',
                    amount: _overallTotal,
                    icon: Icons.savings_outlined,
                    color: Colors.indigo,
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Expenses',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: _openAddExpense,
                    icon: const Icon(Icons.add),
                    label: const Text('Add'),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Expanded(
                child: _expenses.isEmpty
                    ? const Center(
                        child: Text('No expenses yet. Add your first expense.'),
                      )
                    : ListView.builder(
                        itemCount: _expenses.length,
                        itemBuilder: (context, index) {
                          final expense = _expenses[index];
                          return ExpenseCard(
                            expense: expense,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      ExpenseDetailsScreen(expense: expense),
                                ),
                              );
                            },
                            onDelete: () => _deleteExpense(expense),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
