import 'package:flutter/material.dart';

/// Color palette used to color-code notes (stored as `colorIndex` in Drift).
abstract final class NoteColors {
  static const palette = <Color>[
    Color(0xFF90CAF9), // blue
    Color(0xFFA5D6A7), // green
    Color(0xFFFFF59D), // yellow
    Color(0xFFF48FB1), // pink
    Color(0xFFCE93D8), // purple
  ];

  static Color of(int index) => palette[index % palette.length];
}

/// Light and dark Material 3 themes for the desktop app.
abstract final class AppTheme {
  static const _seed = Color(0xFF4E6AF3);

  static ThemeData get light => _base(Brightness.light);
  static ThemeData get dark => _base(Brightness.dark);

  static ThemeData _base(Brightness brightness) {
    final scheme = ColorScheme.fromSeed(
      seedColor: _seed,
      brightness: brightness,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      visualDensity: VisualDensity.comfortable,
      scaffoldBackgroundColor: scheme.surface,
      appBarTheme: AppBarTheme(
        centerTitle: false,
        backgroundColor: scheme.surface,
        scrolledUnderElevation: 0,
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
    );
  }
}
