import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/treasury_provider.dart';
import '../../theme/app_theme.dart';

class PaymentMethodsScreen extends StatelessWidget {
  const PaymentMethodsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final methods = context.watch<TreasuryProvider>().paymentMethods;
    return Scaffold(
      body: methods.isEmpty
          ? const Center(child: Text('لا توجد طرق دفع'))
          : ListView.separated(
              padding: const EdgeInsets.all(12),
              itemCount: methods.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (_, i) => ListTile(
                leading: const Icon(Icons.payment, color: AppColors.primary),
                title: Text(methods[i]),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                  onPressed: () => context
                      .read<TreasuryProvider>()
                      .deletePaymentMethod(methods[i]),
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
        title: const Text('طريقة دفع جديدة'),
        content: TextField(
            controller: ctrl,
            decoration: const InputDecoration(labelText: 'الاسم')),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('إلغاء')),
          FilledButton(
            onPressed: () {
              context.read<TreasuryProvider>().addPaymentMethod(ctrl.text.trim());
              Navigator.pop(context);
            },
            child: const Text('حفظ'),
          ),
        ],
      ),
    );
  }
}
