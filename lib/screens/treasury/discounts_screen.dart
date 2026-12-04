import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/sales_provider.dart';
import '../../models/treasury_models.dart';
import '../../theme/app_theme.dart';

class DiscountsScreen extends StatelessWidget {
  const DiscountsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final discounts = context.watch<SalesProvider>().discounts;
    return Scaffold(
      body: discounts.isEmpty
          ? const Center(child: Text('لا توجد خصومات'))
          : ListView.separated(
              padding: const EdgeInsets.all(12),
              itemCount: discounts.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (_, i) => ListTile(
                leading: const Icon(Icons.percent, color: AppColors.primary),
                title: Text(discounts[i].name),
                subtitle: Text('النسبة: ${discounts[i].percent}%'),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                  onPressed: () =>
                      context.read<SalesProvider>().deleteDiscount(i),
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
    final pctCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('خصم جديد'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'الاسم')),
            TextField(
                controller: pctCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'النسبة %')),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('إلغاء')),
          FilledButton(
            onPressed: () {
              context.read<SalesProvider>().addDiscount(
                    Discount(
                      name: nameCtrl.text.trim(),
                      percent: double.tryParse(pctCtrl.text) ?? 0,
                    ),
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
