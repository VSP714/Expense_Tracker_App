import 'package:flutter/material.dart';
import 'screens/home_screen.dart';
import 'theme/theme_provider.dart';

void main() {
  runApp(const ExpenseTrackerApp());
}

// Theme notifier to toggle between light and dark
final ValueNotifier<bool> themeNotifier = ValueNotifier(false);

class ExpenseTrackerApp extends StatelessWidget {
  const ExpenseTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: themeNotifier,
      builder: (context, isDark, child) {
        return MaterialApp(
          title: 'Expense Tracker',
          theme: isDark ? darkTheme : lightTheme, // ← use isDark to pick theme
          debugShowCheckedModeBanner: false,
          home: ExpensesHomePage(themeNotifier: themeNotifier),
        );
      },
    );
  }
}