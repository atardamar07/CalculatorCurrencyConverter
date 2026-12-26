import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// Material 3 themes generated from the logo's green; light and dark share one seed.
class AppTheme {
  static const Color seed = Color(0xFF0B7350);

  // Android 7 only has white navigation icons, which need a dark bar.
  static bool darkNavigationIcons = true;

  static ThemeData get lightTheme => _build(Brightness.light);
  static ThemeData get darkTheme => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final scheme = ColorScheme.fromSeed(seedColor: seed, brightness: brightness);
    final icons = brightness == Brightness.light ? Brightness.dark : Brightness.light;
    return ThemeData(
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        // Android 15+ ignores the bar colours and draws the app behind both bars; older versions use them.
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarBrightness: brightness, // iOS
          statusBarIconBrightness: icons,
          systemNavigationBarColor:
              brightness == Brightness.light && !darkNavigationIcons ? Colors.black : scheme.surface,
          systemNavigationBarIconBrightness: icons,
        ),
      ),
      dividerTheme: DividerThemeData(color: scheme.outlineVariant),
    );
  }
}
