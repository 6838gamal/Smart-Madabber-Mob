import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/treasury_provider.dart';
import '../../models/treasury_models.dart';
import '../../theme/app_theme.dart';

class BankReconciliationScreen extends StatefulWidget {
  const BankReconciliationScreen({super.key});
  @override
  State<BankReconciliationScreen> createState() =>
      _BankReconciliationScreenState();
}

class _BankReconciliationScreenState extends State<BankReconciliationScreen> {
  BankAccount? _account;
  final _balanceCtrl = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final accounts = context.watch<TreasuryProvider>().bankAccounts;
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            DropdownButtonFormField<BankAccount>(
              decoration: const InputDecoration(labelText: 'الحساب البنكي'),
              value: _account,
              items: accounts
                  .map((e) => DropdownMenuItem(
                      value: e, child: Text('${e.bankName} - ${e.iban}')))
                  .toList(),
              onChanged: (v) => setState(() => _account = v),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _balanceCtrl,
              keyboardType: TextInputType.number,
              decoration:
                  const InputDecoration(labelText: 'الرصيد حسب كشف البنك'),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: () {
                if (_account == null) return;
                final diff = (double.tryParse(_balanceCtrl.text) ?? 0) -
                    _account!.balance;
                showDialog(
                  context: context,
                  builder: (_) => AlertDialog(
                    title: const Text('نتيجة التسوية'),
                    content: Text(
                      'رصيد الدفاتر: ${_account!.balance.toStringAsFixed(2)}\n'
                      'رصيد البنك: ${_balanceCtrl.text}\n'
                      'الفرق: ${diff.toStringAsFixed(2)}',
                    ),
                    actions: [
                      TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('إغلاق')),
                    ],
                  ),
                );
              },
              icon: const Icon(Icons.fact_check_outlined),
              label: const Text('إجراء التسوية'),
            ),
          ],
        ),
      ),
    );
  }
}
