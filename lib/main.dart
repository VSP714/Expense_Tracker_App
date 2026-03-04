import 'package:flutter/material.dart';
import 'screens/home_screen.dart';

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
          theme: isDark ? _darkTheme : _lightTheme,
          debugShowCheckedModeBanner: false,
          home: ExpensesHomePage(themeNotifier: themeNotifier), // Pass notifier
        );
      },
    );
  }
}

// Light theme based on seed color
final ThemeData _lightTheme = ThemeData(
  fontFamily: 'Inter',
  colorScheme: ColorScheme.fromSeed(
    seedColor: const Color.fromARGB(255, 255, 115, 0),
    brightness: Brightness.light,
  ),
  useMaterial3: true,
);

// Dark theme derived from the same seed
final ThemeData _darkTheme = ThemeData(
  fontFamily: 'Inter',
  colorScheme: ColorScheme.fromSeed(
    seedColor: const Color.fromARGB(255, 255, 115, 0),
    brightness: Brightness.dark,
  ),
  useMaterial3: true,
);