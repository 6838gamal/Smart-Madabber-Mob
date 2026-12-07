import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../models/resource.dart';
import '../models/transaction.dart';
import '../models/rule.dart';
import '../models/insight.dart';
import '../models/account.dart';
import '../models/journal_entry.dart';
import '../models/cost_center.dart';
import '../models/app_screen.dart';
export '../models/app_screen.dart';

import '../services/storage_service.dart';
import '../engine/rules_engine.dart';
import '../engine/seed_data.dart';
import '../engine/seed_accounts.dart';
import '../models/recurring_journal.dart';

const _uuid = Uuid();

class AppProvider extends ChangeNotifier {
  final StorageService _storage = StorageService();

  List<Resource> _resources = [];
  List<Transaction> _transactions = [];
  List<Rule> _rules = [];
  List<Insight> _insights = [];
  List<Account> _accounts = [];
  List<JournalEntry> _journalEntries = [];
  List<CostCenter> _costCenters = [];

  // ── التنقل ─────────────────────────────────────────────────
  AppScreen _currentScreen = AppScreen.dashboard;
  final List<AppScreen> _navigationStack = [AppScreen.dashboard];
  Map<String, dynamic> _screenArgs = {};

  bool _isDarkMode = false;
  bool _isLoading = true;
  String _currency = 'YER_NEW';
  String _language = 'ar';

  // ── مجلد حفظ Excel ─────────────────────────────────────────
  String? _exportFolder;
  String? _exportFolderError;

  // ── Getters ────────────────────────────────────────────────
  List<Resource> get resources => List.unmodifiable(_resources);
  List<Transaction> get transactions => List.unmodifiable(_transactions);
  List<Rule> get rules => List.unmodifiable(_rules);
  List<Insight> get insights => List.unmodifiable(_insights);
  List<Account> get accounts => List.unmodifiable(_accounts);
  List<JournalEntry> get journalEntries => List.unmodifiable(_journalEntries);
  List<CostCenter> get costCenters => List.unmodifiable(_costCenters);

  AppScreen get currentScreen => _currentScreen;
  Map<String, dynamic> get screenArgs => Map.unmodifiable(_screenArgs);
  bool get canGoBack => _navigationStack.length > 1;

  bool get isDarkMode => _isDarkMode;
  bool get isLoading => _isLoading;
  String get currency => _currency;
  String get language => _language;
  bool get isArabic => _language == 'ar';

  // ✅ مجلد حفظ Excel
  String? get exportFolder => _exportFolder;
  String? get exportFolderError => _exportFolderError;

  List<Insight> get activeInsights =>
      _insights.where((i) => i.isActive).toList()
        ..sort((a, b) => b.priority.compareTo(a.priority));

  Insight? get decisionOfTheDay => RulesEngine.decisionOfTheDay(_insights);

  int get criticalCount =>
      _resources.where((r) => r.status == ResourceStatus.critical).length;

  int get lowStockCount =>
      _resources.where((r) => r.status == ResourceStatus.low).length;

  List<RecurringJournal> _recurringJournals = [];
  List<RecurringJournal> get recurringJournals =>
      List.unmodifiable(_recurringJournals);

  StorageService get storage => _storage;

  // ── Currency formatting ────────────────────────────────────
  String formatAmount(double amount) {
    final n = amount.toStringAsFixed(0);
    switch (_currency) {
      case 'YER_NEW':
        return '$n ر.ي.ج';
      case 'YER_OLD':
        return '$n ر.ي.ق';
      case 'USD':
        return '\$$n';
      default:
        return '$n $_currency';
    }
  }

  String get currencySymbol {
    switch (_currency) {
      case 'YER_NEW':
        return 'ر.ي.ج';
      case 'YER_OLD':
        return 'ر.ي.ق';
      case 'USD':
        return '\$';
      default:
        return _currency;
    }
  }

  // ── Init ──────────────────────────────────────────────────
  Future<void> init() async {
    await _storage.init();

    if (!_storage.isSeeded) {
      await _seedData();
      await _storage.markSeeded();
    } else {
      _resources = await _storage.loadResources();
      _transactions = await _storage.loadTransactions();
      _rules = await _storage.loadRules();
      _insights = await _storage.loadInsights();
    }

    // ✅ تحميل القيود المحفوظة ومجلد التصدير
    _journalEntries = await _storage.loadJournalEntries();
    _exportFolder = await _storage.loadExportFolder();

    // ✅ التحقق من صلاحية المسار المحفوظ
    await _validateExportFolder();

    if (_accounts.isEmpty) {
      _accounts = seedAccounts;
      if (_journalEntries.isEmpty) {
        _journalEntries = buildSeedJournalEntries();
      }
    }

    final settings = await _storage.loadSettings();
    _isDarkMode = settings['darkMode'] as bool? ?? false;
    _currency = settings['currency'] as String? ?? 'YER_NEW';
    _language = settings['language'] as String? ?? 'ar';

    _runEngine();
    _isLoading = false;
    notifyListeners();
  }

  /// يتحقق من صلاحية مجلد التصدير المحفوظ.
  /// إذا كان غير صالح، يعيده للافتراضي (null).
  Future<void> _validateExportFolder() async {
    final path = _exportFolder;
    if (path == null || path.trim().isEmpty) {
      _exportFolder = null;
      return;
    }

    // على Android قد يكون URI — لا يمكن التحقق منه بسهولة، نتركه
    if (path.startsWith('content://')) {
      return;
    }

    // مسار حقيقي — تأكد أن المجلد موجود
    try {
      final dir = Directory(path);
      final exists = await dir.exists();
      if (!exists) {
        _exportFolder = null;
        await _storage.saveExportFolder(null);
      }
    } catch (_) {
      _exportFolder = null;
      await _storage.saveExportFolder(null);
    }
  }

  Future<void> _seedData() async {
    _resources = seedResources;
    _transactions = buildSeedTransactions(_resources);
    _rules = seedRules;

    await _storage.saveResources(_resources);
    await _storage.saveTransactions(_transactions);
    await _storage.saveRules(_rules);

    _runEngine();
    await _storage.saveInsights(_insights);
  }

  void _runEngine() {
    _insights = RulesEngine.run(
      resources: _resources,
      transactions: _transactions,
      rules: _rules,
    );
  }

  Future<void> _persist() async {
    await Future.wait([
      _storage.saveResources(_resources),
      _storage.saveTransactions(_transactions),
      _storage.saveInsights(_insights),
    ]);
  }

  Future<void> _saveSettings() async {
    await _storage.saveSettings({
      'darkMode': _isDarkMode,
      'currency': _currency,
      'language': _language,
    });
  }

  // ── Export Folder (مجلد حفظ Excel) ✅ ─────────────────────

  /// يضبط مجلد التصدير. مرّر null لإعادة التعيين للافتراضي.
  Future<void> setExportFolder(String? path) async {
    _exportFolderError = null;

    // مسح الحالة السابقة
    final normalized = (path == null || path.trim().isEmpty) ? null : path.trim();

    // تحقق من المسار إن كان حقيقيًا
    if (normalized != null && !normalized.startsWith('content://')) {
      try {
        final dir = Directory(normalized);
        if (!await dir.exists()) {
          await dir.create(recursive: true);
        }
      } catch (e) {
        _exportFolderError = 'تعذّر الوصول للمجلد: $e';
        notifyListeners();
        return;
      }
    }

    _exportFolder = normalized;
    try {
      await _storage.saveExportFolder(normalized);
    } catch (e) {
      _exportFolderError = 'تعذّر حفظ الإعداد: $e';
    }
    notifyListeners();
  }

  /// إعادة تعيين مجلد التصدير للافتراضي
  Future<void> resetExportFolder() async {
    await setExportFolder(null);
  }

  /// يُرجع مسارًا مقروءًا للعرض في الواجهة.
  String get exportFolderDisplay {
    final path = _exportFolder;
    if (path == null || path.isEmpty) return 'افتراضي (مجلد التطبيق)';

    if (!path.startsWith('content://')) return path;

    // محاولة استخراج اسم مجلد مقروء من URI
    try {
      final uri = Uri.parse(path);
      if (uri.pathSegments.isNotEmpty) {
        final last = Uri.decodeComponent(uri.pathSegments.last);
        return last.replaceFirst('primary:', 'الذاكرة الداخلية/');
      }
    } catch (_) {}
    return path;
  }

  /// يتحقق إذا كان المجلد المخصص صالحًا للاستخدام الآن.
  Future<bool> isExportFolderValid() async {
    final path = _exportFolder;
    if (path == null || path.isEmpty) return true; // الافتراضي دائمًا صالح
    if (path.startsWith('content://')) return true; // لا يمكن التحقق
    try {
      return await Directory(path).exists();
    } catch (_) {
      return false;
    }
  }

  // ── Navigation ────────────────────────────────────────────
  void navigateTo(AppScreen screen, {Map<String, dynamic>? args}) {
    if (screen == _currentScreen && args == null) return;
    _navigationStack.add(screen);
    _currentScreen = screen;
    _screenArgs = args ?? {};
    notifyListeners();
  }

  bool goBack() {
    if (_navigationStack.length <= 1) return false;
    _navigationStack.removeLast();
    _currentScreen = _navigationStack.last;
    _screenArgs = {};
    notifyListeners();
    return true;
  }

  void replaceWith(AppScreen screen, {Map<String, dynamic>? args}) {
    if (_navigationStack.isNotEmpty) {
      _navigationStack[_navigationStack.length - 1] = screen;
    } else {
      _navigationStack.add(screen);
    }
    _currentScreen = screen;
    _screenArgs = args ?? {};
    notifyListeners();
  }

  void resetNavigation() {
    _navigationStack
      ..clear()
      ..add(AppScreen.dashboard);
    _currentScreen = AppScreen.dashboard;
    _screenArgs = {};
    notifyListeners();
  }

  // ── Resources ─────────────────────────────────────────────
  Future<void> addResource(Resource resource) async {
    _resources = [..._resources, resource];
    _runEngine();
    await _persist();
    notifyListeners();
  }

  Future<void> updateResource(Resource resource) async {
    _resources =
        _resources.map((r) => r.id == resource.id ? resource : r).toList();
    _runEngine();
    await _persist();
    notifyListeners();
  }

  Future<void> deleteResource(String id) async {
    _resources = _resources.where((r) => r.id != id).toList();
    _transactions = _transactions.where((t) => t.resourceId != id).toList();
    _runEngine();
    await Future.wait([
      _storage.saveResources(_resources),
      _storage.saveTransactions(_transactions),
      _storage.saveInsights(_insights),
    ]);
    notifyListeners();
  }

  // ── Transactions ──────────────────────────────────────────
  Future<void> addTransaction(Transaction txn) async {
    _transactions = [..._transactions, txn];

    final idx = _resources.indexWhere((r) => r.id == txn.resourceId);
    if (idx != -1) {
      final r = _resources[idx];
      final newQty =
          (r.currentQuantity + txn.signedQuantity).clamp(0.0, double.infinity);

      final recentConsume = _transactions
          .where((t) =>
              t.resourceId == txn.resourceId &&
              t.type == TransactionType.consume &&
              DateTime.now().difference(t.date).inDays <= 7)
          .fold(0.0, (s, t) => s + t.quantity);
      final newRate = recentConsume / 7;

      _resources[idx] = r.copyWith(
        currentQuantity: newQty,
        dailyConsumptionRate:
            newRate > 0 ? newRate : r.dailyConsumptionRate,
        lastActivityAt: txn.date,
      );
    }

    _runEngine();
    await Future.wait([
      _storage.saveResources(_resources),
      _storage.saveTransactions(_transactions),
      _storage.saveInsights(_insights),
    ]);
    notifyListeners();
  }

  Future<void> deleteTransaction(String id) async {
    _transactions = _transactions.where((t) => t.id != id).toList();
    _runEngine();
    await Future.wait([
      _storage.saveTransactions(_transactions),
      _storage.saveInsights(_insights),
    ]);
    notifyListeners();
  }

  // ── Rules ─────────────────────────────────────────────────
  Future<void> toggleRule(String id) async {
    _rules = _rules
        .map((r) => r.id == id ? r.copyWith(enabled: !r.enabled) : r)
        .toList();
    _runEngine();
    await Future.wait([
      _storage.saveRules(_rules),
      _storage.saveInsights(_insights),
    ]);
    notifyListeners();
  }

  Future<void> saveRule(Rule rule) async {
    final exists = _rules.any((r) => r.id == rule.id);
    if (exists) {
      _rules = _rules.map((r) => r.id == rule.id ? rule : r).toList();
    } else {
      _rules = [..._rules, rule];
    }
    _runEngine();
    await Future.wait([
      _storage.saveRules(_rules),
      _storage.saveInsights(_insights),
    ]);
    notifyListeners();
  }

  // ── Insights ──────────────────────────────────────────────
  Future<void> dismissInsight(String id) async {
    _insights = _insights
        .map((i) =>
            i.id == id ? i.copyWith(status: InsightStatus.dismissed) : i)
        .toList();
    await _storage.saveInsights(_insights);
    notifyListeners();
  }

  Future<void> resolveInsight(String id) async {
    _insights = _insights
        .map((i) =>
            i.id == id ? i.copyWith(status: InsightStatus.resolved) : i)
        .toList();
    await _storage.saveInsights(_insights);
    notifyListeners();
  }

  Future<void> refreshInsights() async {
    _runEngine();
    await _storage.saveInsights(_insights);
    notifyListeners();
  }

  // ── Settings ──────────────────────────────────────────────
  Future<void> toggleDarkMode() async {
    _isDarkMode = !_isDarkMode;
    await _saveSettings();
    notifyListeners();
  }

  Future<void> setCurrency(String c) async {
    _currency = c;
    await _saveSettings();
    notifyListeners();
  }

  Future<void> setLanguage(String lang) async {
    _language = lang;
    await _saveSettings();
    notifyListeners();
  }

  // ── Analytics helpers ─────────────────────────────────────
  List<Transaction> transactionsForResource(String resourceId) =>
      _transactions.where((t) => t.resourceId == resourceId).toList()
        ..sort((a, b) => b.date.compareTo(a.date));

  List<Transaction> recentTransactions({int days = 7}) {
    final cutoff = DateTime.now().subtract(Duration(days: days));
    return _transactions.where((t) => t.date.isAfter(cutoff)).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  double totalSpent({int days = 30}) {
    final cutoff = DateTime.now().subtract(Duration(days: days));
    return _transactions
        .where((t) =>
            t.type == TransactionType.purchase && t.date.isAfter(cutoff))
        .fold(0.0, (s, t) => s + t.price);
  }

  double totalRevenue({int days = 30}) {
    final cutoff = DateTime.now().subtract(Duration(days: days));
    return _transactions
        .where(
            (t) => t.type == TransactionType.sale && t.date.isAfter(cutoff))
        .fold(0.0, (s, t) => s + (t.price * t.quantity));
  }

  String newResourceId() => _uuid.v4();
  String newTransactionId() => _uuid.v4();
  String newJournalEntryId() => _uuid.v4();
  String newCostCenterId() => _uuid.v4();

  // ── Accounts ──────────────────────────────────────────────
  Account? accountById(String id) {
    try {
      return _accounts.firstWhere((a) => a.id == id);
    } catch (_) {
      return null;
    }
  }

  List<Account> get leafAccounts {
    final parentIds = _accounts
        .where((a) => a.parentId != null)
        .map((a) => a.parentId!)
        .toSet();
    return _accounts
        .where((a) => !parentIds.contains(a.id))
        .toList()
      ..sort((a, b) => a.code.compareTo(b.code));
  }

  List<Account> get sortedLeafAccounts => leafAccounts;

  List<Account> get sortedAccounts =>
      List<Account>.from(_accounts)..sort((a, b) => a.code.compareTo(b.code));

  List<Account> accountsByType(AccountType type) =>
      _accounts.where((a) => a.type == type).toList()
        ..sort((a, b) => a.code.compareTo(b.code));

  List<Account> get cashAccounts {
    return _accounts.where((a) {
      if (a.type != AccountType.asset) return false;
      final name = a.name;
      final code = a.code;
      return name.contains('نقد') ||
          name.contains('صندوق') ||
          name.contains('بنك') ||
          name.contains('خزينة') ||
          code.startsWith('111') ||
          code.startsWith('112');
    }).toList()
      ..sort((a, b) => a.code.compareTo(b.code));
  }

  bool isCashAccount(String accountId) {
    final acc = accountById(accountId);
    if (acc == null) return false;
    if (acc.type != AccountType.asset) return false;
    final name = acc.name;
    final code = acc.code;
    return name.contains('نقد') ||
        name.contains('صندوق') ||
        name.contains('بنك') ||
        name.contains('خزينة') ||
        code.startsWith('111') ||
        code.startsWith('112');
  }

  // ── Journal Entries / Ledger ──────────────────────────────

  List<LedgerMovement> movementsForAccount(
    String accountId, {
    DateTime? from,
    DateTime? to,
  }) {
    final result = <LedgerMovement>[];
    for (final entry in _journalEntries) {
      if (from != null && entry.date.isBefore(from)) continue;
      if (to != null && entry.date.isAfter(to.add(const Duration(days: 1)))) {
        continue;
      }
      for (final line in entry.lines) {
        if (line.accountId != accountId) continue;
        result.add(LedgerMovement(
          entryId: entry.id,
          reference: entry.reference,
          date: entry.date,
          description: line.description ?? entry.description,
          debit: line.debit,
          credit: line.credit,
        ));
      }
    }
    result.sort((a, b) => a.date.compareTo(b.date));
    return result;
  }

  double openingBalanceFor(String accountId, {DateTime? from}) {
    if (from == null) return 0;
    double total = 0;
    for (final entry in _journalEntries) {
      if (!entry.date.isBefore(from)) continue;
      for (final line in entry.lines) {
        if (line.accountId != accountId) continue;
        total += line.debit - line.credit;
      }
    }
    return total;
  }

  double currentBalanceFor(String accountId) {
    double total = 0;
    for (final entry in _journalEntries) {
      for (final line in entry.lines) {
        if (line.accountId != accountId) continue;
        total += line.debit - line.credit;
      }
    }
    return total;
  }

  Map<String, ({double debit, double credit})> totalsByAccount({
    DateTime? from,
    DateTime? to,
  }) {
    final result = <String, ({double debit, double credit})>{};
    for (final entry in _journalEntries) {
      if (from != null && entry.date.isBefore(from)) continue;
      if (to != null && entry.date.isAfter(to.add(const Duration(days: 1)))) {
        continue;
      }
      for (final line in entry.lines) {
        final cur = result[line.accountId] ?? (debit: 0.0, credit: 0.0);
        result[line.accountId] = (
          debit: cur.debit + line.debit,
          credit: cur.credit + line.credit,
        );
      }
    }
    return result;
  }

  List<JournalEntry> entriesInRange({DateTime? from, DateTime? to}) {
    return _journalEntries.where((e) {
      if (from != null && e.date.isBefore(from)) return false;
      if (to != null && e.date.isAfter(to.add(const Duration(days: 1)))) {
        return false;
      }
      return true;
    }).toList()
      ..sort((a, b) => a.date.compareTo(b.date));
  }

  Future<void> addJournalEntry(JournalEntry entry) async {
    if (!entry.isBalanced) {
      throw ArgumentError('القيد غير متوازن: مجموع المدين ≠ مجموع الدائن');
    }
    _journalEntries = [entry, ..._journalEntries];
    await _storage.saveJournalEntries(_journalEntries);
    notifyListeners();
  }

  Future<void> deleteJournalEntry(String id) async {
    _journalEntries = _journalEntries.where((e) => e.id != id).toList();
    await _storage.saveJournalEntries(_journalEntries);
    notifyListeners();
  }

  Future<void> addAccount(Account account) async {
    _accounts = [..._accounts, account];
    notifyListeners();
  }

  Future<void> updateAccount(Account account) async {
    _accounts = _accounts.map((a) => a.id == account.id ? account : a).toList();
    notifyListeners();
  }

  Future<void> deleteAccount(String id) async {
    final hasMovements = _journalEntries.any(
      (e) => e.lines.any((l) => l.accountId == id),
    );
    if (hasMovements) {
      throw ArgumentError('لا يمكن حذف حساب له حركات مرتبطة');
    }
    final hasChildren = _accounts.any((a) => a.parentId == id);
    if (hasChildren) {
      throw ArgumentError('لا يمكن حذف حساب له حسابات فرعية');
    }
    _accounts = _accounts.where((a) => a.id != id).toList();
    notifyListeners();
  }

  // ── Opening Balances ──────────────────────────────────────
  static const String openingBalanceRefPrefix = 'OB-';

  bool isOpeningBalanceEntry(JournalEntry e) =>
      e.reference.startsWith(openingBalanceRefPrefix);

  JournalEntry? get openingBalanceEntry {
    try {
      return _journalEntries.firstWhere(
        (e) => isOpeningBalanceEntry(e),
      );
    } catch (_) {
      return null;
    }
  }

  Map<String, double> get openingBalancesMap {
    final entry = openingBalanceEntry;
    if (entry == null) return {};
    final result = <String, double>{};
    for (final line in entry.lines) {
      final acc = accountById(line.accountId);
      if (acc == null) continue;
      final isDebitNature = acc.type == AccountType.asset ||
          acc.type == AccountType.expense;
      result[line.accountId] =
          isDebitNature ? (line.debit - line.credit) : (line.credit - line.debit);
    }
    return result;
  }

  Future<void> saveOpeningBalances({
    required DateTime date,
    required Map<String, double> balances,
  }) async {
    _journalEntries = _journalEntries
        .where((e) => !isOpeningBalanceEntry(e))
        .toList();

    final lines = <JournalLine>[];
    for (final entry in balances.entries) {
      if (entry.value.abs() < 0.01) continue;
      final acc = accountById(entry.key);
      if (acc == null) continue;
      final isDebitNature = acc.type == AccountType.asset ||
          acc.type == AccountType.expense;
      final v = entry.value;

      final double debit;
      final double credit;
      if (isDebitNature) {
        debit = v > 0 ? v : 0.0;
        credit = v < 0 ? -v : 0.0;
      } else {
        debit = v < 0 ? -v : 0.0;
        credit = v > 0 ? v : 0.0;
      }

      if (debit < 0.01 && credit < 0.01) continue;

      lines.add(JournalLine(
        accountId: entry.key,
        debit: debit,
        credit: credit,
        description: 'رصيد افتتاحي',
      ));
    }

    if (lines.isEmpty) return;

    final totalDebit = lines.fold<double>(0, (s, l) => s + l.debit);
    final totalCredit = lines.fold<double>(0, (s, l) => s + l.credit);
    if ((totalDebit - totalCredit).abs() > 0.01) {
      throw ArgumentError(
        'الأرصدة غير متوازنة: مدين=$totalDebit دائن=$totalCredit',
      );
    }

    final entry = JournalEntry(
      id: newJournalEntryId(),
      reference: '$openingBalanceRefPrefix${date.year}',
      date: date,
      description: 'الأرصدة الافتتاحية للسنة ${date.year}',
      lines: lines,
    );

    _journalEntries = [entry, ..._journalEntries];
    await _storage.saveJournalEntries(_journalEntries);
    notifyListeners();
  }

  // ── Cost Centers ──────────────────────────────────────────
  CostCenter? costCenterById(String id) {
    try {
      return _costCenters.firstWhere((c) => c.id == id);
    } catch (_) {
      return null;
    }
  }

  List<CostCenter> get sortedCostCenters =>
      List<CostCenter>.from(_costCenters)
        ..sort((a, b) => a.code.compareTo(b.code));

  List<CostCenter> get leafCostCenters {
    final parentIds = _costCenters
        .where((c) => c.parentId != null)
        .map((c) => c.parentId!)
        .toSet();
    return _costCenters
        .where((c) => !parentIds.contains(c.id))
        .toList()
      ..sort((a, b) => a.code.compareTo(b.code));
  }

  Future<void> addCostCenter(CostCenter center) async {
    _costCenters = [..._costCenters, center];
    notifyListeners();
  }

  Future<void> updateCostCenter(CostCenter center) async {
    _costCenters =
        _costCenters.map((c) => c.id == center.id ? center : c).toList();
    notifyListeners();
  }

  Future<void> deleteCostCenter(String id) async {
    final hasMovements = _journalEntries.any(
      (e) => e.lines.any((l) => l.costCenterId == id),
    );
    if (hasMovements) {
      throw ArgumentError('لا يمكن حذف مركز له حركات مرتبطة');
    }
    final hasChildren = _costCenters.any((c) => c.parentId == id);
    if (hasChildren) {
      throw ArgumentError('لا يمكن حذف مركز له مراكز فرعية');
    }
    _costCenters = _costCenters.where((c) => c.id != id).toList();
    notifyListeners();
  }

  Map<String, ({double debit, double credit})> totalsByCostCenter({
    DateTime? from,
    DateTime? to,
  }) {
    final result = <String, ({double debit, double credit})>{};
    for (final entry in _journalEntries) {
      if (from != null && entry.date.isBefore(from)) continue;
      if (to != null && entry.date.isAfter(to.add(const Duration(days: 1)))) {
        continue;
      }
      for (final line in entry.lines) {
        final ccId = line.costCenterId;
        if (ccId == null || ccId.isEmpty) continue;
        final cur = result[ccId] ?? (debit: 0.0, credit: 0.0);
        result[ccId] = (
          debit: cur.debit + line.debit,
          credit: cur.credit + line.credit,
        );
      }
    }
    return result;
  }

  // ── Recurring Journals ────────────────────────────────────
  RecurringJournal? recurringJournalById(String id) {
    try {
      return _recurringJournals.firstWhere((r) => r.id == id);
    } catch (_) {
      return null;
    }
  }

  List<RecurringJournal> get sortedRecurringJournals =>
      List<RecurringJournal>.from(_recurringJournals)
        ..sort((a, b) => a.reference.compareTo(b.reference));

  int get dueRecurringCount =>
      _recurringJournals.where((r) => r.isDue).length;

  Future<void> addRecurringJournal(RecurringJournal r) async {
    if (!r.isBalanced) {
      throw ArgumentError('القالب غير متوازن');
    }
    _recurringJournals = [..._recurringJournals, r];
    notifyListeners();
  }

  Future<void> updateRecurringJournal(RecurringJournal r) async {
    if (!r.isBalanced) {
      throw ArgumentError('القالب غير متوازن');
    }
    _recurringJournals =
        _recurringJournals.map((x) => x.id == r.id ? r : x).toList();
    notifyListeners();
  }

  Future<void> deleteRecurringJournal(String id) async {
    _recurringJournals =
        _recurringJournals.where((r) => r.id != id).toList();
    notifyListeners();
  }

  Future<void> toggleRecurringJournal(String id) async {
    _recurringJournals = _recurringJournals
        .map((r) => r.id == id ? r.copyWith(isActive: !r.isActive) : r)
        .toList();
    notifyListeners();
  }

  Future<int> generateDueEntriesFor(String recurringId) async {
    final r = recurringJournalById(recurringId);
    if (r == null) return 0;
    final dates = r.pendingDates();
    if (dates.isEmpty) return 0;

    final generated = <JournalEntry>[];
    DateTime last = r.lastGenerated ?? r.startDate;

    for (final date in dates) {
      final entry = JournalEntry(
        id: newJournalEntryId(),
        reference: '${r.reference}-${_formatCompactDate(date)}',
        date: date,
        description: r.description,
        lines: r.lines,
      );
      generated.add(entry);
      last = date;
    }

    _journalEntries = [...generated, ..._journalEntries];
    _recurringJournals = _recurringJournals
        .map((x) => x.id == r.id ? x.copyWith(lastGenerated: last) : x)
        .toList();
    await _storage.saveJournalEntries(_journalEntries);
    notifyListeners();
    return generated.length;
  }

  Future<int> generateAllDueEntries() async {
    int total = 0;
    final ids = _recurringJournals
        .where((r) => r.isDue)
        .map((r) => r.id)
        .toList();
    for (final id in ids) {
      total += await generateDueEntriesFor(id);
    }
    return total;
  }

  String _formatCompactDate(DateTime d) {
    final y = d.year.toString();
    final m = d.month.toString().padLeft(2, '0');
    final dd = d.day.toString().padLeft(2, '0');
    return '$y$m$dd';
  }
}

// ── LedgerMovement ──────────────────────────────────────────
class LedgerMovement {
  final String entryId;
  final String reference;
  final DateTime date;
  final String description;
  final double debit;
  final double credit;

  const LedgerMovement({
    required this.entryId,
    required this.reference,
    required this.date,
    required this.description,
    required this.debit,
    required this.credit,
  });

  double get net => debit - credit;
}
