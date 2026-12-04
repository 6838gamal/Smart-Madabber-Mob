import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/inventory_provider.dart';
import '../../theme/app_theme.dart';

class StockBalanceScreen extends StatelessWidget {
  const StockBalanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final items = context.watch<InventoryProvider>().items;
    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: DataTable(
          headingRowColor:
              WidgetStatePropertyAll(AppColors.primary.withOpacity(0.1)),
          columns: const [
            DataColumn(label: Text('الصنف')),
            DataColumn(label: Text('الوحدة')),
            DataColumn(label: Text('الرصيد')),
            DataColumn(label: Text('القيمة')),
          ],
          rows: items
              .map((e) => DataRow(cells: [
                    DataCell(Text(e.name)),
                    DataCell(Text(e.unit)),
                    DataCell(Text(e.stock.toStringAsFixed(0))),
                    DataCell(Text((e.stock * e.price).toStringAsFixed(2))),
                  ]))
              .toList(),
        ),
      ),
    );
  }
}
