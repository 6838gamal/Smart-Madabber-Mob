import 'package:flutter/foundation.dart';
import '../models/app_screen.dart';

/// ---------------------------------------------------------------
/// مزوّد التنقل — المسؤول الوحيد عن الشاشة الحالية
/// ---------------------------------------------------------------
class NavigationProvider extends ChangeNotifier {
  AppScreen _currentScreen = AppScreen.dashboard;
  final List<AppScreen> _stack = [AppScreen.dashboard];
  Map<String, dynamic> _args = {};

  // ── Getters ────────────────────────────────────────────────
  AppScreen get currentScreen => _currentScreen;
  Map<String, dynamic> get args => Map.unmodifiable(_args);
  bool get canGoBack => _stack.length > 1;

  // ── Navigation ────────────────────────────────────────────
  void navigateTo(AppScreen screen, {Map<String, dynamic>? args}) {
    debugPrint('🟢 navigateTo: $screen');
    if (screen == _currentScreen && args == null) return;
    _stack.add(screen);
    _currentScreen = screen;
    _args = args ?? {};
    debugPrint('🟢 currentScreen now: $_currentScreen');
    notifyListeners();
  }

  bool goBack() {
    if (_stack.length <= 1) return false;
    _stack.removeLast();
    _currentScreen = _stack.last;
    _args = {};
    notifyListeners();
    return true;
  }

  void replaceWith(AppScreen screen, {Map<String, dynamic>? args}) {
    if (_stack.isNotEmpty) {
      _stack[_stack.length - 1] = screen;
    } else {
      _stack.add(screen);
    }
    _currentScreen = screen;
    _args = args ?? {};
    notifyListeners();
  }

  void reset() {
    _stack
      ..clear()
      ..add(AppScreen.dashboard);
    _currentScreen = AppScreen.dashboard;
    _args = {};
    notifyListeners();
  }
}
