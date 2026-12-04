import 'package:flutter/foundation.dart';
import '../models/sidebar_node.dart';

class NavigationProvider extends ChangeNotifier {
  AppScreen _currentScreen = AppScreen.dashboard;
  AppScreen get currentScreen => _currentScreen;

  void navigateTo(AppScreen screen) {
    if (_currentScreen == screen) return;
    _currentScreen = screen;
    notifyListeners();
  }
}
