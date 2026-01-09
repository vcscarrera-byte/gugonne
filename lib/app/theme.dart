import 'package:flutter/material.dart';

ThemeData buildTheme() {
  const bg = Color(0xFFF2F4F3);        // fundo geral
  const surface = Colors.white;       // cards
  const primary = Color(0xFF0B4D4C);   // verde petróleo
  const accent = Color(0xFFF4C663);    // amarelo suave

  final scheme = ColorScheme.fromSeed(
    seedColor: primary,
    brightness: Brightness.light,
    surface: surface,
    primary: primary,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: bg,

    // AppBar clara e limpa
    appBarTheme: const AppBarTheme(
      centerTitle: false,
      backgroundColor: bg,
      elevation: 0,
      foregroundColor: Colors.black,
      titleTextStyle: TextStyle(
        color: Colors.black,
        fontSize: 18,
        fontWeight: FontWeight.w800,
      ),
    ),

    // Cards
    cardTheme: CardThemeData(
      color: surface,
      elevation: 0,
      shadowColor: Colors.black12,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
    ),

    dividerColor: Colors.black12,

    // Tipografia (mais médica, mais legível)
    textTheme: const TextTheme(
      headlineSmall: TextStyle(
        fontWeight: FontWeight.w800,
        color: Colors.black,
      ),
      titleLarge: TextStyle(
        fontWeight: FontWeight.w800,
        color: Colors.black,
      ),
      titleMedium: TextStyle(
        fontWeight: FontWeight.w700,
        color: Colors.black87,
      ),
      bodyMedium: TextStyle(
        height: 1.5,
        color: Colors.black87,
      ),
      bodySmall: TextStyle(
        color: Colors.black54,
      ),
    ),

    // Botão principal
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: primary,
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(52),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        textStyle: const TextStyle(
          fontWeight: FontWeight.w900,
          fontSize: 16,
        ),
      ),
    ),

    // Botão secundário
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: primary,
        side: const BorderSide(color: Color(0xFF0B4D4C)),
        minimumSize: const Size.fromHeight(52),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        textStyle: const TextStyle(fontWeight: FontWeight.w700),
      ),
    ),

    // Bottom navigation mais clara
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: Colors.white,
      selectedItemColor: Color(0xFF0B4D4C),
      unselectedItemColor: Colors.black54,
      selectedLabelStyle: TextStyle(fontWeight: FontWeight.w700),
    ),

    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Colors.white,
      indicatorColor: accent.withOpacity(0.35),
      labelTextStyle: WidgetStateProperty.all(
        const TextStyle(fontWeight: FontWeight.w700),
      ),
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          color: states.contains(WidgetState.selected) ? primary : Colors.black54,
        ),
      ),
    ),
  );
}
