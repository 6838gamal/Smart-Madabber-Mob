import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/treasury_provider.dart';
import '../../models/treasury_models.dart';
import '../../theme/app_theme.dart';

class CashboxesScreen extends StatelessWidget {
  const CashboxesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final boxes = context.watch<TreasuryProvider>().cashboxes;
    return Scaffold(
      body: boxes.isEmpty
          ? const Center(child: Text('لا توجد خزائن'))
          : ListView.separated(
              padding: const EdgeInsets.all(12),
              itemCount: boxes.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (_, i) => ListTile(
                leading: const Icon(Icons.savings_outlined,
                    color: AppColors.primary),
                title: Text(boxes[i].name),
                trailing: Text('${boxes[i].balance.toStringAsFixed(2)}',
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                onLongPress: () => context
                    .read<TreasuryProvider>()
                    .deleteCashbox(boxes[i].name),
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
    final balCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('خزينة جديدة'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'الاسم')),
            TextField(
                controller: balCtrl,
                keyboardType: TextInputType.number,
                decoration:
                    const InputDecoration(labelText: 'الرصيد الافتتاحي')),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('إلغاء')),
          FilledButton(
            onPressed: () {
              context.read<TreasuryProvider>().addCashbox(
                    Cashbox(
                      name: nameCtrl.text.trim(),
                      balance: double.tryParse(balCtrl.text) ?? 0,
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
