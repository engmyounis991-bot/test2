import 'package:flutter/material.dart';

const Color kSeed = Color(0xFF1A3A6B);
const Color kGold = Color(0xFFCBA135);

ThemeData buildLight() {
  return ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(seedColor: kSeed),
    scaffoldBackgroundColor: const Color(0xFFF6F8FC),
    inputDecorationTheme: const InputDecorationTheme(
      filled: true,
      isDense: true,
      border: OutlineInputBorder(),
    ),
    appBarTheme: const AppBarTheme(centerTitle: false),
  );
}

ThemeData buildDark() {
  return ThemeData(
    useMaterial3: true,
    colorScheme:
        ColorScheme.fromSeed(seedColor: kSeed, brightness: Brightness.dark),
    inputDecorationTheme: const InputDecorationTheme(
      filled: true,
      isDense: true,
      border: OutlineInputBorder(),
    ),
    appBarTheme: const AppBarTheme(centerTitle: false),
  );
}

const LinearGradient kHeaderGradient = LinearGradient(
  begin: Alignment.topRight,
  end: Alignment.bottomLeft,
  colors: [Color(0xFF1A3A6B), Color(0xFF2E5A9E)],
);
