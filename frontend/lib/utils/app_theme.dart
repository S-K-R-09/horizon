import 'package:flutter/material.dart';

const primaryBlue = Color(0xFF2463C9);
const iceBlue = Color(0xFFEDF5FD);
const navy = Color(0xFF12284B);
const muted = Color(0xFF526B89);

ThemeData horizonTheme() => ThemeData(
  useMaterial3: true,
  scaffoldBackgroundColor: iceBlue,
  colorScheme: ColorScheme.fromSeed(seedColor: primaryBlue),
  textTheme: ThemeData.light().textTheme.apply(bodyColor: navy, displayColor: navy),
  appBarTheme: const AppBarTheme(backgroundColor: iceBlue, foregroundColor: navy,
      surfaceTintColor: Colors.transparent),
  navigationBarTheme: const NavigationBarThemeData(
      backgroundColor: Colors.white, indicatorColor: Color(0xFFDCEAFF)),
);

BoxDecoration panelDecoration({Color color = Colors.white}) => BoxDecoration(
    color: color, borderRadius: BorderRadius.circular(16));
