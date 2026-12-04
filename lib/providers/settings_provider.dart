import 'package:flutter/foundation.dart';

/// إعدادات التطبيق: اللغة، الوضع الداكن، حالة التحميل
class SettingsProvider extends ChangeNotifier {
  String _language = 'ar';
  bool _isDarkMode = false;
  bool _isLoading = true;

  // ── Getters ──────────────────────────────────────────────
  String get language => _language;
  bool get isDarkMode => _isDarkMode;
  bool get isLoading => _isLoading;

  // ── Setters ──────────────────────────────────────────────
  void setLanguage(String lang) {
    if (_language == lang) return;
    _language = lang;
    notifyListeners();
  }

  void toggleTheme() {
    _isDarkMode = !_isDarkMode;
    notifyListeners();
  }

  void setDarkMode(bool value) {
    if (_isDarkMode == value) return;
    _isDarkMode = value;
    notifyListeners();
  }

  /// تُستدعى من `main()` بعد تحميل التخزين
  Future<void> init() async {
    // TODO: اقرأ اللغة والوضع الداكن من التخزين هنا
    // مثال:
    // final prefs = await SharedPreferences.getInstance();
    // _language = prefs.getString('language') ?? 'ar';
    // _isDarkMode = prefs.getBool('isDarkMode') ?? false;
    await Future<void>.delayed(const Duration(milliseconds: 300));
    _isLoading = false;
    notifyListeners();
  }

  void markLoaded() {
    if (!_isLoading) return;
    _isLoading = false;
    notifyListeners();
  }
}
