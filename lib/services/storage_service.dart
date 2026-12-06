import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/resource.dart';
import '../models/transaction.dart';
import '../models/rule.dart';
import '../models/insight.dart';
import '../models/customer.dart';
import '../models/sales_invoice.dart';
import '../models/sales_document.dart';
import '../models/supplier.dart';
import '../models/purchase_invoice.dart';
import '../models/purchase_document.dart';
import '../models/treasury_models.dart';
import '../models/journal_entry.dart';

class StorageService {
  static const _resourcesKey = 'sm_resources';
  static const _transactionsKey = 'sm_transactions';
  static const _rulesKey = 'sm_rules';
  static const _insightsKey = 'sm_insights';
  static const _settingsKey = 'sm_settings';
  static const _seededKey = 'sm_seeded';
  static const _customersKey = 'sm_customers';
  static const _salesInvoicesKey = 'sm_sales_invoices';
  static const _salesDocumentsKey = 'sm_sales_documents';
  static const _suppliersKey = 'sm_suppliers';
  static const _purchaseInvoicesKey = 'sm_purchase_invoices';
  static const _purchaseDocumentsKey = 'sm_purchase_documents';
  static const _discountsKey = 'sm_discounts';
  static const _journalEntriesKey = 'sm_journal_entries';

  SharedPreferences? _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  SharedPreferences get prefs {
    if (_prefs == null) throw StateError('StorageService not initialized');
    return _prefs!;
  }

  // ─── Resources ────────────────────────────────────────────────────────────

  Future<List<Resource>> loadResources() async {
    final json = prefs.getString(_resourcesKey);
    if (json == null) return [];
    final list = jsonDecode(json) as List;
    return list.map((e) => Resource.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> saveResources(List<Resource> resources) async {
    await prefs.setString(_resourcesKey, jsonEncode(resources.map((r) => r.toJson()).toList()));
  }

  // ─── Transactions ──────────────────────────────────────────────────────────

  Future<List<Transaction>> loadTransactions() async {
    final json = prefs.getString(_transactionsKey);
    if (json == null) return [];
    final list = jsonDecode(json) as List;
    return list.map((e) => Transaction.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> saveTransactions(List<Transaction> transactions) async {
    await prefs.setString(_transactionsKey, jsonEncode(transactions.map((t) => t.toJson()).toList()));
  }

  // ─── Rules ────────────────────────────────────────────────────────────────

  Future<List<Rule>> loadRules() async {
    final json = prefs.getString(_rulesKey);
    if (json == null) return [];
    final list = jsonDecode(json) as List;
    return list.map((e) => Rule.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> saveRules(List<Rule> rules) async {
    await prefs.setString(_rulesKey, jsonEncode(rules.map((r) => r.toJson()).toList()));
  }

  // ─── Insights ─────────────────────────────────────────────────────────────

  Future<List<Insight>> loadInsights() async {
    final json = prefs.getString(_insightsKey);
    if (json == null) return [];
    final list = jsonDecode(json) as List;
    return list.map((e) => Insight.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> saveInsights(List<Insight> insights) async {
    await prefs.setString(_insightsKey, jsonEncode(insights.map((i) => i.toJson()).toList()));
  }

  // ─── Customers (العملاء) ──────────────────────────────────────────────────

  Future<List<Customer>> loadCustomers() async {
    final json = prefs.getString(_customersKey);
    if (json == null) return [];
    final list = jsonDecode(json) as List;
    return list.map((e) => Customer.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> saveCustomers(List<Customer> customers) async {
    await prefs.setString(_customersKey, jsonEncode(customers.map((c) => c.toJson()).toList()));
  }

  // ─── Sales Invoices (فواتير البيع) ────────────────────────────────────────

  Future<List<SalesInvoice>> loadSalesInvoices() async {
    final json = prefs.getString(_salesInvoicesKey);
    if (json == null) return [];
    final list = jsonDecode(json) as List;
    return list.map((e) => SalesInvoice.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> saveSalesInvoices(List<SalesInvoice> invoices) async {
    await prefs.setString(_salesInvoicesKey, jsonEncode(invoices.map((i) => i.toJson()).toList()));
  }

  // ─── Sales Documents (عروض/أوامر/مرتجعات) ─────────────────────────────────

  Future<List<SalesDocument>> loadSalesDocuments() async {
    final json = prefs.getString(_salesDocumentsKey);
    if (json == null) return [];
    final list = jsonDecode(json) as List;
    return list.map((e) => SalesDocument.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> saveSalesDocuments(List<SalesDocument> docs) async {
    await prefs.setString(_salesDocumentsKey, jsonEncode(docs.map((d) => d.toJson()).toList()));
  }

  // ─── Suppliers (الموردون) ─────────────────────────────────────────────────

  Future<List<Supplier>> loadSuppliers() async {
    final json = prefs.getString(_suppliersKey);
    if (json == null) return [];
    final list = jsonDecode(json) as List;
    return list.map((e) => Supplier.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> saveSuppliers(List<Supplier> suppliers) async {
    await prefs.setString(_suppliersKey, jsonEncode(suppliers.map((s) => s.toJson()).toList()));
  }

  // ─── Purchase Invoices (فواتير الشراء) ────────────────────────────────────

  Future<List<PurchaseInvoice>> loadPurchaseInvoices() async {
    final json = prefs.getString(_purchaseInvoicesKey);
    if (json == null) return [];
    final list = jsonDecode(json) as List;
    return list.map((e) => PurchaseInvoice.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> savePurchaseInvoices(List<PurchaseInvoice> invoices) async {
    await prefs.setString(_purchaseInvoicesKey, jsonEncode(invoices.map((i) => i.toJson()).toList()));
  }

  // ─── Purchase Documents (أوامر/مرتجعات شراء) ──────────────────────────────

  Future<List<PurchaseDocument>> loadPurchaseDocuments() async {
    final json = prefs.getString(_purchaseDocumentsKey);
    if (json == null) return [];
    final list = jsonDecode(json) as List;
    return list.map((e) => PurchaseDocument.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> savePurchaseDocuments(List<PurchaseDocument> docs) async {
    await prefs.setString(_purchaseDocumentsKey, jsonEncode(docs.map((d) => d.toJson()).toList()));
  }

  // ─── Discounts (الخصومات) ─────────────────────────────────────────────────

  Future<List<Discount>> loadDiscounts() async {
    final json = prefs.getString(_discountsKey);
    if (json == null) return [];
    final list = jsonDecode(json) as List;
    return list.map((e) => Discount.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> saveDiscounts(List<Discount> discounts) async {
    await prefs.setString(
      _discountsKey,
      jsonEncode(discounts.map((d) => d.toJson()).toList()),
    );
  }

  // ─── Journal Entries (القيود المحاسبية) ───────────────────────────────────

  Future<List<JournalEntry>> loadJournalEntries() async {
    final json = prefs.getString(_journalEntriesKey);
    if (json == null) return [];
    final list = jsonDecode(json) as List;
    return list
        .map((e) => JournalEntry.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveJournalEntries(List<JournalEntry> entries) async {
    await prefs.setString(
      _journalEntriesKey,
      jsonEncode(entries.map((e) => e.toJson()).toList()),
    );
  }

  Future<void> addJournalEntry(JournalEntry entry) async {
    final list = await loadJournalEntries();
    list.add(entry);
    await saveJournalEntries(list);
  }

  Future<void> deleteJournalEntry(String id) async {
    final list = await loadJournalEntries();
    list.removeWhere((e) => e.id == id);
    await saveJournalEntries(list);
  }

  Future<void> updateJournalEntry(JournalEntry entry) async {
    final list = await loadJournalEntries();
    final idx = list.indexWhere((e) => e.id == entry.id);
    if (idx >= 0) {
      list[idx] = entry;
    } else {
      list.add(entry);
    }
    await saveJournalEntries(list);
  }

  // ─── Settings ─────────────────────────────────────────────────────────────

  Future<Map<String, dynamic>> loadSettings() async {
    final json = prefs.getString(_settingsKey);
    if (json == null) return {};
    return jsonDecode(json) as Map<String, dynamic>;
  }

  Future<void> saveSettings(Map<String, dynamic> settings) async {
    await prefs.setString(_settingsKey, jsonEncode(settings));
  }

  // ─── Seed check ───────────────────────────────────────────────────────────

  bool get isSeeded => prefs.getBool(_seededKey) ?? false;
  Future<void> markSeeded() => prefs.setBool(_seededKey, true);
}
