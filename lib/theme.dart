import 'package:material_ui/material_ui.dart';

class Brand {
  static const green = Color(0xFF0B5A34);
  static const navy = Color(0xFF16244A);
  static const greenLight = Color(0xFFE3F1E8);
  static const gold = Color(0xFFF4B400);
  static const goldLight = Color(0xFFFFF4D1);
  static const red = Color(0xFFD23A2E);
  static const redLight = Color(0xFFFDECEA);
  static const blue = Color(0xFF2F5FD0);
  static const ink = Color(0xFF14201A);
  static const muted = Color(0xFF4E5A54);
  static const line = Color(0xFFE3E8E5);
  static const bg = Color(0xFFF6F7F5);
}

ThemeData buildTheme() {
  final scheme = ColorScheme.fromSeed(seedColor: Brand.green, primary: Brand.green, secondary: Brand.gold, error: Brand.red, surface: Colors.white);
  const fonts = ['NotoSansMyanmar'];
  final base = ThemeData(useMaterial3: true, colorScheme: scheme, fontFamily: 'Inter', fontFamilyFallback: fonts);
  final r12 = RoundedRectangleBorder(borderRadius: BorderRadius.circular(12));
  return base.copyWith(
    scaffoldBackgroundColor: Brand.bg,
    textTheme: base.textTheme.apply(bodyColor: Brand.ink, displayColor: Brand.ink, fontFamilyFallback: fonts),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.white,
      foregroundColor: Brand.ink,
      elevation: 0,
      scrolledUnderElevation: 1,
      centerTitle: false,
      titleTextStyle: TextStyle(fontFamily: 'Inter', fontFamilyFallback: fonts, fontSize: 19, fontWeight: FontWeight.w700, color: Brand.ink),
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Brand.line),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(64, 52),
        shape: r12,
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, fontFamily: 'Inter', fontFamilyFallback: fonts),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(64, 52),
        shape: r12,
        foregroundColor: Brand.green,
        side: const BorderSide(color: Brand.green, width: 1.4),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, fontFamily: 'Inter', fontFamilyFallback: fonts),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Brand.line),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Brand.line),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Brand.green, width: 2),
      ),
    ),
    chipTheme: base.chipTheme.copyWith(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      side: const BorderSide(color: Brand.line),
      selectedColor: Brand.greenLight,
      labelStyle: const TextStyle(fontFamily: 'Inter', fontFamilyFallback: fonts, color: Brand.ink),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Colors.white,
      indicatorColor: Brand.greenLight,
      labelTextStyle: WidgetStateProperty.all(const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, fontFamily: 'Inter', fontFamilyFallback: fonts)),
    ),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
    dividerTheme: const DividerThemeData(color: Brand.line, space: 1),
  );
}
