import 'package:flutter/material.dart';

class AppTheme {
  static const Color primary = Color(0xFF1a73e8);
  static const Color primaryLight = Color(0xFFe8f0fe);
  static const Color surface = Color(0xFFffffff);
  static const Color background = Color(0xFFF8F9FA);
  static const Color onSurface = Color(0xFF202124);
  static const Color subtitle = Color(0xFF5f6368);
  static const Color divider = Color(0xFFe0e0e0);

  static ThemeData get lightTheme => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: primary,
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: background,
        appBarTheme: const AppBarTheme(
          backgroundColor: surface,
          foregroundColor: onSurface,
          elevation: 0,
          scrolledUnderElevation: 1,
          centerTitle: false,
          titleTextStyle: TextStyle(
            color: onSurface,
            fontSize: 22,
            fontWeight: FontWeight.w600,
          ),
        ),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: primary,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(16)),
          ),
        ),
        cardTheme: CardThemeData(
          color: surface,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: const BorderSide(color: divider),
          ),
        ),
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: surface,
          indicatorColor: primaryLight,
          elevation: 3,
          shadowColor: Colors.black12,
          labelTextStyle: WidgetStateProperty.all(
            const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
          ),
        ),
        listTileTheme: const ListTileThemeData(
          contentPadding: EdgeInsets.symmetric(horizontal: 16),
        ),
        dividerTheme: const DividerThemeData(
          color: divider,
          thickness: 1,
          space: 1,
        ),
      );

  static const List<Color> _avatarColors = [
    Color(0xFF1a73e8),
    Color(0xFF34a853),
    Color(0xFFea4335),
    Color(0xFF9334e6),
    Color(0xFF00acc1),
    Color(0xFFe84393),
    Color(0xFF46bdc6),
    Color(0xFF43a047),
    Color(0xFFf4511e),
    Color(0xFF039be5),
  ];

  static Color avatarColorForName(String name) {
    if (name.isEmpty) return _avatarColors[0];
    return _avatarColors[name.codeUnitAt(0) % _avatarColors.length];
  }
}
