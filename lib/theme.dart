import 'package:material_ui/material_ui.dart';

const brandPink = Color(0xFFB74093);
const background = Color(0xFF1F1D20);
const surface = Color(0xFF2C292E);

final appTheme = ThemeData(
  colorScheme: ColorScheme.fromSeed(
    seedColor: brandPink,
    brightness: Brightness.dark,
    surface: background,
  ),
  scaffoldBackgroundColor: background,
  appBarTheme: const AppBarThemeData(
    backgroundColor: brandPink,
    foregroundColor: Colors.white,
    surfaceTintColor: Colors.transparent,
    scrolledUnderElevation: 0,
    titleTextStyle: TextStyle(
      fontFamily: 'DORAEMON',
      fontSize: 30,
      color: Colors.white,
    ),
  ),
);
