import 'package:flutter/foundation.dart';
import '../models/treasury_models.dart';

class TreasuryProvider extends ChangeNotifier {
  // ── سندات القبض ──────────────────────────────────────
  final List<Voucher> _receiptVouchers = [];
  List<Voucher> get receiptVouchers => List.unmodifiable(_receiptVouchers);

  void addReceiptVoucher(Voucher v) {
    _receiptVouchers.add(v);
    notifyListeners();
  }

  void deleteReceiptVoucher(int index) {
    _receiptVouchers.removeAt(index);
    notifyListeners();
  }

  // ── سندات الصرف ──────────────────────────────────────
  final List<Voucher> _paymentVouchers = [];
  List<Voucher> get paymentVouchers => List.unmodifiable(_paymentVouchers);

  void addPaymentVoucher(Voucher v) {
    _paymentVouchers.add(v);
    notifyListeners();
  }

  void deletePaymentVoucher(int index) {
    _paymentVouchers.removeAt(index);
    notifyListeners();
  }

  // ── طرق الدفع ────────────────────────────────────────
  final List<String> _paymentMethods = ['نقدي', 'شيك', 'تحويل بنكي'];
  List<String> get paymentMethods => List.unmodifiable(_paymentMethods);

  void addPaymentMethod(String m) {
    if (m.isEmpty || _paymentMethods.contains(m)) return;
    _paymentMethods.add(m);
    notifyListeners();
  }

  void deletePaymentMethod(String m) {
    _paymentMethods.remove(m);
    notifyListeners();
  }

  // ── الخزائن ──────────────────────────────────────────
  final List<Cashbox> _cashboxes = [];
  List<Cashbox> get cashboxes => List.unmodifiable(_cashboxes);

  void addCashbox(Cashbox c) {
    _cashboxes.add(c);
    notifyListeners();
  }

  void deleteCashbox(String name) {
    _cashboxes.removeWhere((e) => e.name == name);
    notifyListeners();
  }

  // ── الحسابات البنكية ─────────────────────────────────
  final List<BankAccount> _bankAccounts = [];
  List<BankAccount> get bankAccounts => List.unmodifiable(_bankAccounts);

  void addBankAccount(BankAccount a) {
    _bankAccounts.add(a);
    notifyListeners();
  }

  void deleteBankAccount(String iban) {
    _bankAccounts.removeWhere((e) => e.iban == iban);
    notifyListeners();
  }

  // ── الشيكات ──────────────────────────────────────────
  final List<Cheque> _cheques = [];
  List<Cheque> get cheques => List.unmodifiable(_cheques);

  void addCheque(Cheque c) {
    _cheques.add(c);
    notifyListeners();
  }

  void deleteCheque(int index) {
    _cheques.removeAt(index);
    notifyListeners();
  }

  List<Cheque> get incomingCheques =>
      _cheques.where((c) => c.direction == 'in').toList();

  List<Cheque> get outgoingCheques =>
      _cheques.where((c) => c.direction == 'out').toList();

  List<Cheque> get dueCheques => _cheques.where((c) {
        try {
          final due = DateTime.parse(c.dueDate);
          return due.isBefore(DateTime.now().add(const Duration(days: 7)));
        } catch (_) {
          return false;
        }
      }).toList();
}
