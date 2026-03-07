import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/expense.dart';
import 'add_expense_screen.dart';
import '../utils/payment_icons.dart';

// Part A — Reusable Expense Item Widget

class ExpenseItem extends StatelessWidget {
  final Expense expense;
  final VoidCallback? onTap;

  const ExpenseItem({
    super.key,
    required this.expense,
    this.onTap,
  });

  static final _shortDate = DateFormat('MMM d');
  static final _currency = NumberFormat.currency(locale: 'en_PH', symbol: '₱');


  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      elevation: 1.5,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: ListTile(
        onTap: onTap,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          radius: 22,
          backgroundColor: colorScheme.secondaryContainer,
          child: Icon(
            paymentIcon(expense.paymentMethod),
            color: colorScheme.onSecondaryContainer,
            size: 20,
          ),
        ),
        title: Text(
          expense.title,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 3),
          child: Text(
            '${expense.paymentMethod}  ·  ${_shortDate.format(expense.date)}',
            style: TextStyle(
              fontSize: 12,
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        trailing: Text(
          _currency.format(expense.amount),
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 15,
            color: colorScheme.primary,
          ),
        ),
      ),
    );
  }
}


//Expense List Screen 

class ExpenseListScreen extends StatefulWidget {
  /// The shared list reference passed in from home_screen.
  final List<Expense> expenses;

  const ExpenseListScreen({
    super.key,
    required this.expenses,
  });

  @override
  State<ExpenseListScreen> createState() => _ExpenseListScreenState();
}

class _ExpenseListScreenState extends State<ExpenseListScreen> {
  static final _currency =
      NumberFormat.currency(locale: 'en_PH', symbol: '₱');

  double get _total =>
      widget.expenses.fold(0.0, (sum, e) => sum + e.amount);

  // Open Edit Screen 
  Future<void> _openEditExpensePage(int index) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AddExpensePage(
          existingExpense: widget.expenses[index],
          editIndex: index,
        ),
      ),
    );

    if (result is EditResult && mounted) {
      setState(() => widget.expenses[result.index] = result.expense);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Updated: ${result.expense.title}'),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  // Open Add Screen 
  Future<void> _openAddExpensePage() async {
    final Expense? expense = await Navigator.push<Expense>(
      context,
      MaterialPageRoute(builder: (_) => const AddExpensePage()),
    );

    if (expense != null && mounted) {
      setState(() => widget.expenses.add(expense));
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Added: ${expense.title}'),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  // Empty State 
  Widget _buildEmptyState() {
    final colorScheme = Theme.of(context).colorScheme;

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.receipt_long_outlined,
            size: 72,
            color: colorScheme.onSurfaceVariant.withValues(alpha: 0.4),
          ),
          const SizedBox(height: 16),
          Text(
            'No expenses yet',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Tap + to add one',
            style: TextStyle(
              fontSize: 14,
              color: colorScheme.onSurfaceVariant.withValues(alpha: 0.7),
            ),
          ),
        ],
      ),
    );
  }

  // Total Banner 
  Widget _buildTotalBanner() {
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Card(
        elevation: 3,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total Expenses',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              Text(
                _currency.format(_total),
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: colorScheme.primary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // List Rendering
  Widget _buildList() {
    return Column(
      children: [
        _buildTotalBanner(),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.only(top: 8, bottom: 100),
            itemCount: widget.expenses.length,
            separatorBuilder: (_, _) => const SizedBox(height: 0),
            itemBuilder: (context, index) {
              return ExpenseItem(
                expense: widget.expenses[index],
                onTap: () => _openEditExpensePage(index),
              );
            },
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('All Expenses'),
        backgroundColor: colorScheme.inversePrimary,
      ),
      body: widget.expenses.isEmpty ? _buildEmptyState() : _buildList(),
      floatingActionButton: FloatingActionButton.extended(
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        onPressed: _openAddExpensePage,
        icon: const Icon(Icons.add),
        label: const Text('Add'),
      ),
    );
  }
}