import 'package:flutter/foundation.dart';

class CoreProvider extends ChangeNotifier {
  String _companyName = 'شركتي';
  String get companyName => _companyName;
  set companyName(String v) { _companyName = v; notifyListeners(); }

  String _currency = 'ر.ي';
  String get currency => _currency;
  set currency(String v) { _currency = v; notifyListeners(); }

  final List<String> _branches = ['الفرع الرئيسي'];
  List<String> get branches => List.unmodifiable(_branches);
  void addBranch(String b) { _branches.add(b); notifyListeners(); }
  void deleteBranch(String b) { _branches.remove(b); notifyListeners(); }
}
