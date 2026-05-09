import 'package:flutter/material.dart';

final ThemeData darkMode = ThemeData(
  useMaterial3: true,
  brightness: Brightness.dark,
  colorScheme: ColorScheme.fromSeed(
    seedColor: const Color(0xFF2DD4BF),
    brightness: Brightness.dark,
  ).copyWith(
    primary: const Color(0xFF2DD4BF),
    onPrimary: const Color(0xFF062927),
    secondary: const Color(0xFF1F2A2A),
    onSecondary: const Color(0xFFF4FBFA),
    tertiary: const Color(0xFF465A57),
    surface: const Color(0xFF101818),
    onSurface: const Color(0xFFF4FBFA),
  ),
  scaffoldBackgroundColor: const Color(0xFF0B1111),
  appBarTheme: const AppBarTheme(
    centerTitle: true,
    backgroundColor: Colors.transparent,
    foregroundColor: Color(0xFFF4FBFA),
    elevation: 0,
    scrolledUnderElevation: 0,
  ),
  iconTheme: const IconThemeData(color: Color(0xFFF4FBFA)),
  textTheme: const TextTheme(
    bodyMedium: TextStyle(fontSize: 15, color: Color(0xFFF4FBFA)),
    bodyLarge: TextStyle(fontSize: 16, color: Color(0xFFF4FBFA)),
    titleMedium: TextStyle(fontWeight: FontWeight.w600, color: Color(0xFFF4FBFA)),
    titleLarge: TextStyle(fontWeight: FontWeight.w700, color: Color(0xFFF4FBFA)),
    headlineSmall: TextStyle(fontWeight: FontWeight.w700, color: Color(0xFFF4FBFA)),
  ),
);
