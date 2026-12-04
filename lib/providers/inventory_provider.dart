import 'package:flutter/foundation.dart';
import '../models/inventory_models.dart';

class InventoryProvider extends ChangeNotifier {
  // ── الأصناف ──────────────────────────────────────────
  final List<InventoryItem> _items = [];
  List<InventoryItem> get items => List.unmodifiable(_items);

  void addItem(InventoryItem item) {
    _items.add(item);
    notifyListeners();
  }

  void updateItem(InventoryItem item) {
    final idx = _items.indexWhere((e) => e.id == item.id);
    if (idx != -1) {
      _items[idx] = item;
      notifyListeners();
    }
  }

  void deleteItem(String id) {
    _items.removeWhere((e) => e.id == id);
    notifyListeners();
  }

  // ── مجموعات الأصناف ──────────────────────────────────
  final List<ItemGroup> _itemGroups = [];
  List<ItemGroup> get itemGroups => List.unmodifiable(_itemGroups);

  void saveItemGroup(ItemGroup g) {
    final idx = _itemGroups.indexWhere((e) => e.id == g.id);
    if (idx == -1) {
      _itemGroups.add(g);
    } else {
      _itemGroups[idx] = g;
    }
    notifyListeners();
  }

  void deleteItemGroup(String id) {
    _itemGroups.removeWhere((e) => e.id == id);
    notifyListeners();
  }

  // ── الوحدات ──────────────────────────────────────────
  final List<String> _units = ['قطعة', 'كرتون', 'كجم', 'لتر', 'متر'];
  List<String> get units => List.unmodifiable(_units);

  void addUnit(String u) {
    if (u.isEmpty || _units.contains(u)) return;
    _units.add(u);
    notifyListeners();
  }

  void deleteUnit(String u) {
    _units.remove(u);
    notifyListeners();
  }

  // ── المخازن ──────────────────────────────────────────
  final List<Warehouse> _warehouses = [];
  List<Warehouse> get warehouses => List.unmodifiable(_warehouses);

  void addWarehouse(Warehouse w) {
    _warehouses.add(w);
    notifyListeners();
  }

  void deleteWarehouse(String name) {
    _warehouses.removeWhere((e) => e.name == name);
    notifyListeners();
  }

  // ── التحويل بين المخازن ──────────────────────────────
  final List<StockTransfer> _transfers = [];
  List<StockTransfer> get transfers => List.unmodifiable(_transfers);

  void transferStock({
    required String from,
    required String to,
    required String itemId,
    required double qty,
  }) {
    if (from == to || qty <= 0) return;
    _transfers.add(StockTransfer(
      from: from,
      to: to,
      itemId: itemId,
      qty: qty,
      date: DateTime.now(),
    ));
    notifyListeners();
  }

  // ── التسويات ─────────────────────────────────────────
  void adjustStock({
    required String itemId,
    required double newQty,
    required String reason,
  }) {
    final idx = _items.indexWhere((e) => e.id == itemId);
    if (idx == -1) return;
    final old = _items[idx];
    _items[idx] = InventoryItem(
      id: old.id,
      name: old.name,
      unit: old.unit,
      price: old.price,
      stock: newQty,
    );
    notifyListeners();
  }

  // ── التالف ───────────────────────────────────────────
  final List<StockDamage> _damages = [];
  List<StockDamage> get damages => List.unmodifiable(_damages);

  void addDamage({
    required String itemId,
    required double qty,
    required String note,
  }) {
    final item = _items.firstWhere((e) => e.id == itemId);
    _damages.add(StockDamage(
      itemName: item.name,
      qty: qty,
      note: note,
      date: DateTime.now(),
    ));
    notifyListeners();
  }
}
