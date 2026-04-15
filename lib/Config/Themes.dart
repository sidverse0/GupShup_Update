import 'package:flutter/material.dart';
import 'package:sampark/Config/Colors.dart';

// 🔥 WHATSAPP THEME COLORS 🔥
const Color waPrimary = Color(0xFF128C7E);   // WhatsApp Teal Green
const Color waAccent = Color(0xFF25D366);    // WhatsApp Light Green
const Color waText = Color(0xFF111B21);      // Dark Text Color

var lightTheme = ThemeData(
  brightness: Brightness.light,
  useMaterial3: true,
  fontFamily: "Poppins",
  // 🔥 FIX: Background White rakha hai taaki TabBar ke sath jud kar 'Dabba' jaisa feel de
  scaffoldBackgroundColor: Colors.white, 
  
  appBarTheme: const AppBarTheme(
    backgroundColor: waPrimary, // Dark Teal Top
    elevation: 0, 
    scrolledUnderElevation: 0,
    iconTheme: IconThemeData(color: Colors.white), 
    actionsIconTheme: IconThemeData(color: Colors.white),
  ),
  
  tabBarTheme: const TabBarThemeData(
    labelColor: Colors.white, 
    unselectedLabelColor: Colors.white70, 
    indicatorColor: Colors.white, // 🔥 FIX: Indicator White hoga tabhi wo dabba effect aayega
    indicatorSize: TabBarIndicatorSize.tab,
  ),
  
  colorScheme: const ColorScheme.light(
    primary: waPrimary, 
    secondary: waAccent,
    background: Colors.white,
    surface: Colors.white, 
    onBackground: waText, 
    onSurface: waText,
    onPrimary: Colors.white, 
    primaryContainer: waPrimary, 
    onPrimaryContainer: Colors.white,
  ),
  
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: const Color(0xFFF5F7FB), // Halka grey form inputs ke liye
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(15),
      borderSide: BorderSide.none,
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(15),
      borderSide: const BorderSide(color: waPrimary, width: 2),
    ),
  ),
);

var darkTheme = ThemeData(
  brightness: Brightness.dark,
  useMaterial3: true,
  fontFamily: "Poppins",
  appBarTheme: AppBarTheme(
    backgroundColor: dContainerColor,
    elevation: 0,
    iconTheme: const IconThemeData(color: Colors.white), 
  ),
  inputDecorationTheme: InputDecorationTheme(
    fillColor: dBackgroundColor,
    filled: true,
    border: OutlineInputBorder(
      borderSide: BorderSide.none,
      borderRadius: BorderRadius.circular(15),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(15),
      borderSide: const BorderSide(color: waAccent, width: 2),
    ),
  ),
  colorScheme: const ColorScheme.dark(
    primary: waPrimary, 
    secondary: waAccent,
    onPrimary: Colors.white,
    background: dBackgroundColor,
    onBackground: dOnBackgroundColor,
    primaryContainer: dContainerColor,
    onPrimaryContainer: donContainerColor,
  ),
  textTheme: const TextTheme(
    headlineLarge: TextStyle(
      fontSize: 32,
      color: Colors.white, 
      fontWeight: FontWeight.w800,
    ),
    bodyLarge: TextStyle(
      fontSize: 18,
      color: dOnBackgroundColor,
      fontWeight: FontWeight.w500,
    ),
    bodyMedium: TextStyle(
      fontSize: 15,
      color: dOnBackgroundColor,
      fontWeight: FontWeight.w500,
    ),
  ),
);