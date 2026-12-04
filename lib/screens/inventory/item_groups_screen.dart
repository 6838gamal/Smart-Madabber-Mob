import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/inventory_provider.dart';
import '../../models/inventory_models.dart';
import '../../theme/app_theme.dart';

class ItemGroupsScreen extends StatelessWidget {
  const ItemGroupsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<InventoryProvider>();
    final groups = provider.itemGroups;

    return Scaffold(
      body: groups.isEmpty
          ? const Center(child: Text('لا توجد مجموعات'))
          : ListView.separated(
              padding: const EdgeInsets.all(12),
              itemCount: groups.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (_, i) => ListTile(
                leading: const Icon(Icons.folder_outlined,
                    color: AppColors.primary),
                title: Text(groups[i].name),
                subtitle: Text('عدد الأصناف: ${groups[i].itemsCount}'),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                  onPressed: () => context
                      .read<InventoryProvider>()
                      .deleteItemGroup(groups[i].id),
                ),
                onTap: () => _showDialog(context, groups[i].name),
              ),
            ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        onPressed: () => _showDialog(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showDialog(BuildContext context, [String? current]) {
    final ctrl = TextEditingController(text: current ?? '');
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(current == null ? 'مجموعة جديدة' : 'تعديل مجموعة'),
        content: TextField(
          controller: ctrl,
          decoration: const InputDecoration(labelText: 'اسم المجموعة'),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('إلغاء')),
          FilledButton(
            onPressed: () {
              context
                  .read<InventoryProvider>()
                  .saveItemGroup(ItemGroup(name: ctrl.text.trim()));
              Navigator.pop(context);
            },
            child: const Text('حفظ'),
          ),
        ],
      ),
    );
  }
}
