import 'package:flutter/material.dart';

const kDark = Color(0xFF2F2F2F);
const kGreen = Color(0xFF5E8C7E);
const kGrey = Color(0xFFF1F1F4);

ThemeData buildTheme() {
  return ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: Colors.white,
    colorScheme: ColorScheme.fromSeed(seedColor: kDark),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.white,
      foregroundColor: kDark,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
    ),
    navigationBarTheme: const NavigationBarThemeData(
      backgroundColor: Colors.white,
      indicatorColor: kGrey,
    ),
  );
}
