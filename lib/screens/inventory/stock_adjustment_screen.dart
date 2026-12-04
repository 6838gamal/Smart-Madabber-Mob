import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/inventory_provider.dart';
import '../../models/inventory_models.dart';
import '../../theme/app_theme.dart';

class StockAdjustmentScreen extends StatefulWidget {
  const StockAdjustmentScreen({super.key});
  @override
  State<StockAdjustmentScreen> createState() => _StockAdjustmentScreenState();
}

class _StockAdjustmentScreenState extends State<StockAdjustmentScreen> {
  InventoryItem? _item;
  final _qtyCtrl = TextEditingController();
  String _reason = 'جرد';

  @override
  Widget build(BuildContext context) {
    final items = context.watch<InventoryProvider>().items;
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            DropdownButtonFormField<InventoryItem>(
              decoration: const InputDecoration(labelText: 'الصنف'),
              value: _item,
              items: items
                  .map((e) => DropdownMenuItem(value: e, child: Text(e.name)))
                  .toList(),
              onChanged: (v) => setState(() => _item = v),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _qtyCtrl,
              keyboardType: TextInputType.number,
              decoration:
                  const InputDecoration(labelText: 'الكمية الفعلية بعد الجرد'),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              decoration: const InputDecoration(labelText: 'السبب'),
              value: _reason,
              items: const [
                DropdownMenuItem(value: 'جرد', child: Text('جرد')),
                DropdownMenuItem(value: 'تالف', child: Text('تالف')),
                DropdownMenuItem(value: 'فقد', child: Text('فقد')),
              ],
              onChanged: (v) => setState(() => _reason = v!),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: () {
                if (_item == null) return;
                context.read<InventoryProvider>().adjustStock(
                      itemId: _item!.id,
                      newQty: double.tryParse(_qtyCtrl.text) ?? 0,
                      reason: _reason,
                    );
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('تم حفظ التسوية')),
                );
                Navigator.pop(context);
              },
              icon: const Icon(Icons.tune),
              label: const Text('حفظ التسوية'),
            ),
          ],
        ),
      ),
    );
  }
}
