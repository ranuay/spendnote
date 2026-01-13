import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'screen/homepage.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  // Default tema: Dark Mode (sesuai gambar)
  bool _isDarkMode = true;

  void _gantiTema() {
    setState(() {
      _isDarkMode = !_isDarkMode;
    });
  }

  @override
  Widget build(BuildContext context) {
    // --- DARK MODE COLORS ---
    const Color darkBg = Color(0xFF0A0A0A);
    const Color darkSurface = Color(0xFF1A1A1A);
    const Color darkText = Colors.white;

    // --- LIGHT MODE COLORS ---
    const Color lightBg = Color(0xFFF5F5F7);
    const Color lightSurface = Colors.white;
    const Color lightText = Color(0xFF1D1D1F);

    // Accent Colors
    const Color primaryPurple = Color(0xFF9B8DFF);

    return MaterialApp(
      title: 'SpendNote',
      debugShowCheckedModeBanner: false,

      themeMode: _isDarkMode ? ThemeMode.dark : ThemeMode.light,

      // --- TEMA GELAP ---
      darkTheme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: darkBg,
        primaryColor: primaryPurple,
        cardColor: darkSurface,
        canvasColor: darkSurface,
        colorScheme: const ColorScheme.dark(
          primary: primaryPurple,
          surface: darkSurface,
          onSurface: darkText,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: darkBg,
          foregroundColor: darkText,
          elevation: 0,
          systemOverlayStyle: SystemUiOverlayStyle.light,
        ),
        textTheme: ThemeData.dark().textTheme.apply(
          fontFamily: 'Inter',
          bodyColor: darkText,
          displayColor: darkText,
        ),
        snackBarTheme: SnackBarThemeData(
          backgroundColor: darkSurface,
          contentTextStyle: const TextStyle(color: darkText),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          behavior: SnackBarBehavior.floating,
        ),
      ),

      // --- TEMA TERANG ---
      theme: ThemeData.light().copyWith(
        scaffoldBackgroundColor: lightBg,
        primaryColor: primaryPurple,
        cardColor: lightSurface,
        canvasColor: lightSurface,
        colorScheme: const ColorScheme.light(
          primary: primaryPurple,
          surface: lightSurface,
          onSurface: lightText,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: lightBg,
          foregroundColor: lightText,
          elevation: 0,
          systemOverlayStyle: SystemUiOverlayStyle.dark,
        ),
        textTheme: ThemeData.light().textTheme.apply(
          fontFamily: 'Inter',
          bodyColor: lightText,
          displayColor: lightText,
        ),
        snackBarTheme: SnackBarThemeData(
          backgroundColor: lightSurface,
          contentTextStyle: const TextStyle(color: lightText),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          behavior: SnackBarBehavior.floating,
        ),
      ),

      home: HomePage(
        isDarkMode: _isDarkMode,
        onThemeChanged: _gantiTema,
      ),
    );
  }
}