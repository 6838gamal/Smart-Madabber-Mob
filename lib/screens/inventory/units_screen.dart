import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/inventory_provider.dart';
import '../../theme/app_theme.dart';

class UnitsScreen extends StatelessWidget {
  const UnitsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final units = context.watch<InventoryProvider>().units;
    return Scaffold(
      body: units.isEmpty
          ? const Center(child: Text('لا توجد وحدات'))
          : ListView.separated(
              padding: const EdgeInsets.all(12),
              itemCount: units.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (_, i) => ListTile(
                leading: const Icon(Icons.straighten, color: AppColors.primary),
                title: Text(units[i]),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                  onPressed: () =>
                      context.read<InventoryProvider>().deleteUnit(units[i]),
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
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('وحدة جديدة'),
        content: TextField(
          controller: ctrl,
          decoration: const InputDecoration(labelText: 'اسم الوحدة'),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('إلغاء')),
          FilledButton(
            onPressed: () {
              context.read<InventoryProvider>().addUnit(ctrl.text.trim());
              Navigator.pop(context);
            },
            child: const Text('حفظ'),
          ),
        ],
      ),
    );
  }
}
