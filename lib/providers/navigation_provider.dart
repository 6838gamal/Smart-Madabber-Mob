import 'package:flutter/foundation.dart';
import '../models/app_screen.dart';   // ✅ مصدر واحد للحقيقة

class NavigationProvider extends ChangeNotifier {
  AppScreen _currentScreen = AppScreen.dashboard;

  AppScreen get currentScreen => _currentScreen;

  void navigateTo(AppScreen screen) {
    if (_currentScreen == screen) return;
    _currentScreen = screen;
    notifyListeners();
  }
}
