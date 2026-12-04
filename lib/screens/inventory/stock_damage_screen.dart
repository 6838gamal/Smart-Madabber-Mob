import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/inventory_provider.dart';
import '../../models/inventory_models.dart';

class StockDamageScreen extends StatefulWidget {
  const StockDamageScreen({super.key});
  @override
  State<StockDamageScreen> createState() => _StockDamageScreenState();
}

class _StockDamageScreenState extends State<StockDamageScreen> {
  InventoryItem? _item;
  final _qtyCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<InventoryProvider>();
    final items = provider.items;
    final damages = provider.damages;

    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                DropdownButtonFormField<InventoryItem>(
                  decoration: const InputDecoration(labelText: 'الصنف'),
                  value: _item,
                  items: items
                      .map((e) =>
                          DropdownMenuItem(value: e, child: Text(e.name)))
                      .toList(),
                  onChanged: (v) => setState(() => _item = v),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _qtyCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'الكمية التالفة'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _noteCtrl,
                  decoration: const InputDecoration(labelText: 'ملاحظات'),
                ),
                const SizedBox(height: 8),
                FilledButton.icon(
                  onPressed: () {
                    if (_item == null) return;
                    context.read<InventoryProvider>().addDamage(
                          itemId: _item!.id,
                          qty: double.tryParse(_qtyCtrl.text) ?? 0,
                          note: _noteCtrl.text.trim(),
                        );
                    _qtyCtrl.clear();
                    _noteCtrl.clear();
                    setState(() => _item = null);
                  },
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('تسجيل تالف'),
                ),
              ],
            ),
          ),
          const Divider(),
          Expanded(
            child: damages.isEmpty
                ? const Center(child: Text('لا توجد توالف مسجلة'))
                : ListView.builder(
                    itemCount: damages.length,
                    itemBuilder: (_, i) => ListTile(
                      leading: const Icon(Icons.warning_amber,
                          color: Colors.orange),
                      title: Text(damages[i].itemName),
                      subtitle: Text(damages[i].note),
                      trailing: Text('${damages[i].qty}'),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
