import 'package:flutter/material.dart';

class AppTheme {
  static const String zhikrFont = 'NotoNaskhArabic';

  static ThemeData light() => _build(Brightness.light);
  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final scheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF0F5C4D),
      brightness: brightness,
    );
    return ThemeData(
      colorScheme: scheme,
      fontFamily: 'Vazirmatn',
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        centerTitle: true,
      ),
    );
  }
}
