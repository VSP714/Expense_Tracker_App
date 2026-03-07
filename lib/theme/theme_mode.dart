import 'package:flutter/material.dart';

// Light theme based on seed color
final ThemeData lightTheme = ThemeData(
  fontFamily: 'Inter',
  colorScheme: ColorScheme.fromSeed(
    seedColor: const Color.fromARGB(255, 255, 98, 0),
    brightness: Brightness.light,
  ),
  useMaterial3: true,
);

// Dark theme derived from the same seed
final ThemeData darkTheme = ThemeData(
  fontFamily: 'Inter',
  colorScheme: ColorScheme.fromSeed(
    seedColor: const Color.fromARGB(255, 255, 98, 0),
    brightness: Brightness.dark,
  ),
  useMaterial3: true,
);

// Notifier to toggle between light and dark
final ValueNotifier<bool> themeNotifier = ValueNotifier(false);

// Kept for backwards compatibility if used elsewhere
ThemeData get currentTheme => themeNotifier.value ? darkTheme : lightTheme;