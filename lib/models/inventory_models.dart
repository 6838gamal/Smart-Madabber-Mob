class InventoryItem {
  final String id;
  final String name;
  final String unit;
  final double price;
  final double stock;

  InventoryItem({
    required this.id,
    required this.name,
    required this.unit,
    required this.price,
    required this.stock,
  });
}

class ItemGroup {
  final String id;
  final String name;
  final int itemsCount;

  ItemGroup({String? id, required this.name, this.itemsCount = 0})
      : id = id ?? DateTime.now().millisecondsSinceEpoch.toString();
}

class Warehouse {
  final String name;
  final String? location;
  Warehouse({required this.name, this.location});
}

// ✅ أُضيف: كان مفقوداً بالكامل
class StockTransfer {
  final String from;
  final String to;
  final String itemId;
  final double qty;
  final DateTime date;

  StockTransfer({
    required this.from,
    required this.to,
    required this.itemId,
    required this.qty,
    required this.date,
  });
}

// ✅ أُضيف: حقل date
class StockDamage {
  final String itemName;
  final double qty;
  final String note;
  final DateTime date;

  StockDamage({
    required this.itemName,
    required this.qty,
    required this.note,
    required this.date,
  });
}
