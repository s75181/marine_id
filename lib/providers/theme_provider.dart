import 'package:flutter/material.dart';

/// Always dark — no light mode toggle (project requirement).
class ThemeProvider extends ChangeNotifier {
  ThemeMode get themeMode => ThemeMode.dark;
  bool get isDark => true;
}

