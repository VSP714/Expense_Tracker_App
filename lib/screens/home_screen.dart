import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/expense.dart';
import 'add_expense_screen.dart';
import 'expense_list_screen.dart';
import '../utils/payment_icons.dart';

class ExpensesHomePage extends StatefulWidget {
  final ValueNotifier<bool> themeNotifier;
  const ExpensesHomePage({super.key, required this.themeNotifier});

  @override
  State<ExpensesHomePage> createState() => _ExpensesHomePageState();
}

class _ExpensesHomePageState extends State<ExpensesHomePage> {
  final List<Expense> _expenses = [];

  final _dateFormat = DateFormat('MMM d, yyyy');
  final _currencyFormat = NumberFormat.currency(locale: 'en_PH', symbol: '₱');



  Future<void> _openAddExpensePage() async {
    final Expense? expense = await Navigator.push<Expense>(
      context,
      MaterialPageRoute(builder: (context) => const AddExpensePage()),
    );

    if (expense != null) {
      setState(() => _expenses.add(expense));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Added: ${expense.title}'),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    }
  }

  Future<void> _openEditExpensePage(int index) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddExpensePage(
          existingExpense: _expenses[index],
          editIndex: index,
        ),
      ),
    );

    if (result is EditResult && mounted) {
      setState(() => _expenses[result.index] = result.expense);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Updated: ${result.expense.title}'),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  // ── Navigate to the dedicated Expense List Screen ──
  Future<void> _openExpenseListScreen() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ExpenseListScreen(expenses: _expenses),
      ),
    );
    // Refresh home after returning (list may have changed)
    setState(() {});
  }

  double get _total => _expenses.fold(0.0, (sum, e) => sum + e.amount);

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Expense Tracker'),
        backgroundColor: colorScheme.inversePrimary,
        actions: [
          // ── View All button ──────────────────────
          
            TextButton.icon(
              onPressed: _openExpenseListScreen,
              icon: const Icon(Icons.list_alt),
              label: const Text('View All'),
            ),
          // ── Dark mode toggle ─────────────────────
          Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: Transform.scale(
              scale: 0.7,
              child: ValueListenableBuilder<bool>(
                valueListenable: widget.themeNotifier,
                builder: (context, isDark, _) {
                  return Switch(
                    value: isDark,
                    onChanged: (value) {
                      widget.themeNotifier.value = value;
                    },
                    activeThumbColor: colorScheme.primary,
                  );
                },
              ),
            ),
          ),
        ],
      ),
      body: _expenses.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(24.0),
                child: Text(
                  'No expenses yet.\nStart tracking your spending',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 16,
                  ),
                ),
              ),
            )
          : Column(
              children: [
                // Total banner
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: Card(
                    elevation: 3,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 18),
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
                            _currencyFormat.format(_total),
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
                ),
                // Recent expenses list (last 3)
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Recent',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                      if (_expenses.length > 3)
                        GestureDetector(
                          onTap: _openExpenseListScreen,
                          child: Text(
                            'See all',
                            style: TextStyle(
                              fontSize: 13,
                              color: colorScheme.primary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    // Show only the 3 most recent on home
                    itemCount: _expenses.length.clamp(0, 3),
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      // Show most recent first
                      final reversedIndex = _expenses.length - 1 - index;
                      final e = _expenses[reversedIndex];
                      return ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 4, vertical: 6),
                        leading: CircleAvatar(
                          backgroundColor: colorScheme.secondaryContainer,
                          child: Icon(
                            paymentIcon(e.paymentMethod),
                            color: colorScheme.onSecondaryContainer,
                            size: 20,
                          ),
                        ),
                        title: Text(
                          e.title,
                          style:
                              const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(
                          '${e.paymentMethod}  ·  ${_dateFormat.format(e.date)}',
                          style: const TextStyle(fontSize: 12),
                        ),
                        trailing: Text(
                          _currencyFormat.format(e.amount),
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                            color: colorScheme.primary,
                          ),
                        ),
                        onTap: () => _openEditExpensePage(reversedIndex),
                      );
                    },
                  ),
                ),
              ],
            ),
      floatingActionButton: FloatingActionButton.extended(
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        onPressed: _openAddExpensePage,
        icon: const Icon(Icons.add),
        label: const Text('Add'),
      ),
    );
  }
}