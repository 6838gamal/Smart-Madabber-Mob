import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/app_provider.dart';
import '../../theme/app_theme.dart';

class PaymentVouchersScreen extends StatelessWidget {
  const PaymentVouchersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vouchers = context.watch<AppProvider>().paymentVouchers;
    return Scaffold(
      body: vouchers.isEmpty
          ? const Center(child: Text('لا توجد سندات صرف'))
          : ListView.separated(
              padding: const EdgeInsets.all(12),
              itemCount: vouchers.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (_, i) {
                final v = vouchers[i];
                return ListTile(
                  leading:
                      const Icon(Icons.call_made, color: Colors.redAccent),
                  title: Text(v.party),
                  subtitle: Text(v.date),
                  trailing: Text('${v.amount.toStringAsFixed(2)}',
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
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('سند صرف جديد'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
                controller: partyCtrl,
                decoration: const InputDecoration(labelText: 'الجهة / المورد')),
            TextField(
                controller: amountCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'المبلغ')),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('إلغاء')),
          FilledButton(
            onPressed: () {
              context.read<AppProvider>().addPaymentVoucher(
                    Voucher(
                      party: partyCtrl.text.trim(),
                      amount: double.tryParse(amountCtrl.text) ?? 0,
                      date: DateTime.now().toString().split(' ').first,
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
