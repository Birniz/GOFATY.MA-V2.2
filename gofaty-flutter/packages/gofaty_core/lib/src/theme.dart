import 'package:material_ui/material_ui.dart';

class GofatyTheme {
  const GofatyTheme._();
  static const green = Color(0xFF176B45);
  static const deepGreen = Color(0xFF104B35);
  static const cream = Color(0xFFFFF8E9);
  static const lime = Color(0xFFC8E66B);
  static const orange = Color(0xFFF28A35);

  static ThemeData light() => ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: cream,
    colorScheme: ColorScheme.fromSeed(seedColor: green, primary: green,
      secondary: orange, surface: Colors.white),
    appBarTheme: const AppBarTheme(backgroundColor: cream,
      foregroundColor: Color(0xFF1D2B24), elevation: 0),
    cardTheme: CardThemeData(color: Colors.white, elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18))),
  );
}
