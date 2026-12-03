import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/app_provider.dart';
import '../../theme/app_theme.dart';

enum ChequeFilter { incoming, outgoing, due }

class ChequesScreen extends StatelessWidget {
  final ChequeFilter filter;
  const ChequesScreen({super.key, required this.filter});

  @override
  Widget build(BuildContext context) {
    final all = context.watch<AppProvider>().cheques;
    final list = all.where((c) {
      switch (filter) {
        case ChequeFilter.incoming:
          return c.direction == 'in';
        case ChequeFilter.outgoing:
          return c.direction == 'out';
        case ChequeFilter.due:
          return DateTime.parse(c.dueDate).isBefore(
              DateTime.now().add(const Duration(days: 7)));
      }
    }).toList();

    return Scaffold(
      body: list.isEmpty
          ? const Center(child: Text('لا توجد شيكات'))
          : ListView.separated(
              padding: const EdgeInsets.all(12),
              itemCount: list.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (_, i) {
                final c = list[i];
                final color =
                    c.direction == 'in' ? Colors.green : Colors.redAccent;
                return ListTile(
                  leading: Icon(
                    c.direction == 'in' ? Icons.south_west : Icons.north_east,
                    color: color,
                  ),
                  title: Text(c.party),
                  subtitle: Text('استحقاق: ${c.dueDate}'),
                  trailing: Text(c.amount.toStringAsFixed(2),
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        onPressed: () => _add(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _add(BuildContext context) {
    final partyCtrl = TextEditingController();
    final amountCtrl = TextEditingController();
    final dueCtrl = TextEditingController();
    String direction = filter == ChequeFilter.outgoing ? 'out' : 'in';

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: const Text('شيك جديد'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                value: direction,
                decoration: const InputDecoration(labelText: 'النوع'),
                items: const [
                  DropdownMenuItem(value: 'in', child: Text('وارد')),
                  DropdownMenuItem(value: 'out', child: Text('صادر')),
                ],
                onChanged: (v) => setS(() => direction = v!),
              ),
              TextField(
                  controller: partyCtrl,
                  decoration: const InputDecoration(labelText: 'الطرف')),
              TextField(
                  controller: amountCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'المبلغ')),
              TextField(
                  controller: dueCtrl,
                  decoration:
                      const InputDecoration(labelText: 'تاريخ الاستحقاق (YYYY-MM-DD)')),
            ],
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('إلغاء')),
            FilledButton(
              onPressed: () {
                context.read<AppProvider>().addCheque(
                      Cheque(
                        party: partyCtrl.text.trim(),
                        amount: double.tryParse(amountCtrl.text) ?? 0,
                        dueDate: dueCtrl.text.trim(),
                        direction: direction,
                      ),
                    );
                Navigator.pop(context);
              },
              child: const Text('حفظ'),
            ),
          ],
        ),
      ),
    );
  }
}
