import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/inventory_provider.dart';
import '../../models/inventory_models.dart';
import '../../theme/app_theme.dart';

class WarehousesListScreen extends StatelessWidget {
  const WarehousesListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final warehouses = context.watch<InventoryProvider>().warehouses;
    return Scaffold(
      body: warehouses.isEmpty
          ? const Center(child: Text('لا توجد مخازن'))
          : ListView.separated(
              padding: const EdgeInsets.all(12),
              itemCount: warehouses.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (_, i) => ListTile(
                leading: const Icon(Icons.warehouse_outlined,
                    color: AppColors.primary),
                title: Text(warehouses[i].name),
                subtitle: Text(warehouses[i].location ?? ''),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                  onPressed: () => context
                      .read<InventoryProvider>()
                      .deleteWarehouse(warehouses[i].name),
                ),
              ),
            ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        onPressed: () => _add(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _add(BuildContext context) {
    final nameCtrl = TextEditingController();
    final locCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('مخزن جديد'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'اسم المخزن')),
            TextField(
                controller: locCtrl,
                decoration: const InputDecoration(labelText: 'الموقع')),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('إلغاء')),
          FilledButton(
            onPressed: () {
              context.read<InventoryProvider>().addWarehouse(
                    Warehouse(
                        name: nameCtrl.text.trim(),
                        location: locCtrl.text.trim()),
                  );
              Navigator.pop(context);
            },
            child: const Text('حفظ'),
          ),
        ],
      ),
    );
  }
}
