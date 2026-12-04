import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/treasury_provider.dart';
import '../../models/treasury_models.dart';
import '../../theme/app_theme.dart';

class BankAccountsScreen extends StatelessWidget {
  const BankAccountsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final accounts = context.watch<TreasuryProvider>().bankAccounts;
    return Scaffold(
      body: accounts.isEmpty
          ? const Center(child: Text('لا توجد حسابات بنكية'))
          : ListView.separated(
              padding: const EdgeInsets.all(12),
              itemCount: accounts.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (_, i) => ListTile(
                leading: const Icon(Icons.account_balance,
                    color: AppColors.primary),
                title: Text(accounts[i].bankName),
                subtitle: Text('IBAN: ${accounts[i].iban}'),
                trailing: Text('${accounts[i].balance.toStringAsFixed(2)}',
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                onLongPress: () => context
                    .read<TreasuryProvider>()
                    .deleteBankAccount(accounts[i].iban),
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
    final bankCtrl = TextEditingController();
    final ibanCtrl = TextEditingController();
    final balCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('حساب بنكي جديد'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
                controller: bankCtrl,
                decoration: const InputDecoration(labelText: 'اسم البنك')),
            TextField(
                controller: ibanCtrl,
                decoration: const InputDecoration(labelText: 'IBAN')),
            TextField(
                controller: balCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'الرصيد')),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('إلغاء')),
          FilledButton(
            onPressed: () {
              context.read<TreasuryProvider>().addBankAccount(
                    BankAccount(
                      bankName: bankCtrl.text.trim(),
                      iban: ibanCtrl.text.trim(),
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
