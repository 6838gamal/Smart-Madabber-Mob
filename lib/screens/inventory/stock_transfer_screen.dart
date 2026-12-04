import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/inventory_provider.dart';
import '../../models/inventory_models.dart';
import '../../theme/app_theme.dart';

class StockTransferScreen extends StatefulWidget {
  const StockTransferScreen({super.key});
  @override
  State<StockTransferScreen> createState() => _StockTransferScreenState();
}

class _StockTransferScreenState extends State<StockTransferScreen> {
  String? _from;
  String? _to;
  final _qtyCtrl = TextEditingController();
  InventoryItem? _item;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<InventoryProvider>();
    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DropdownButtonFormField<String>(
              decoration: const InputDecoration(labelText: 'من مخزن'),
              value: _from,
              items: provider.warehouses
                  .map((w) =>
                      DropdownMenuItem(value: w.name, child: Text(w.name)))
                  .toList(),
              onChanged: (v) => setState(() => _from = v),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              decoration: const InputDecoration(labelText: 'إلى مخزن'),
              value: _to,
              items: provider.warehouses
                  .map((w) =>
                      DropdownMenuItem(value: w.name, child: Text(w.name)))
                  .toList(),
              onChanged: (v) => setState(() => _to = v),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<InventoryItem>(
              decoration: const InputDecoration(labelText: 'الصنف'),
              value: _item,
              items: provider.items
                  .map((e) => DropdownMenuItem(value: e, child: Text(e.name)))
                  .toList(),
              onChanged: (v) => setState(() => _item = v),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _qtyCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'الكمية'),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: () {
                if (_from == null || _to == null || _item == null) return;
                context.read<InventoryProvider>().transferStock(
                      from: _from!,
                      to: _to!,
                      itemId: _item!.id,
                      qty: double.tryParse(_qtyCtrl.text) ?? 0,
                    );
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('تم التحويل بنجاح')),
                );
                Navigator.pop(context);
              },
              icon: const Icon(Icons.swap_horiz),
              label: const Text('تنفيذ التحويل'),
            ),
          ],
        ),
      ),
    );
  }
}
