import 'dart:io';
import 'package:excel/excel.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import '../models/journal_entry.dart';

class EntryExcelService {
  static const _fileName = 'entries.xlsx';
  static const _sheetName = 'Entries';

  Future<Directory> _appDir() async {
    final dir = await getApplicationDocumentsDirectory();
    final sub = Directory(p.join(dir.path, 'accounting'));
    if (!await sub.exists()) await sub.create(recursive: true);
    return sub;
  }

  Future<File> _file() async =>
      File(p.join((await _appDir()).path, _fileName));

  Future<String> appendEntry(JournalEntry entry) async {
    final file = await _file();
    Excel excel;
    Sheet sheet;

    if (await file.exists()) {
      final bytes = await file.readAsBytes();
      excel = Excel.decodeBytes(bytes);
      sheet = excel.sheets[_sheetName] ?? excel[_sheetName];
      if (sheet.maxRows == 0) _writeHeader(sheet);
    } else {
      excel = Excel.createExcel();
      sheet = excel[_sheetName];
      if (excel.sheets.containsKey('Sheet1')) excel.delete('Sheet1');
      _writeHeader(sheet);
    }

    final dateStr =
        '${entry.date.year}-${entry.date.month.toString().padLeft(2, '0')}-${entry.date.day.toString().padLeft(2, '0')}';

    for (final l in entry.lines) {
      sheet.appendRow([
        TextCellValue(dateStr),
        TextCellValue(entry.reference),
        TextCellValue(l.accountId),                 // ✅ accountId
        TextCellValue(l.description ?? ''),         // ✅ nullable → ''
        DoubleCellValue(l.debit),
        DoubleCellValue(l.credit),
        TextCellValue(entry.description),           // ✅ وصف القيد
        TextCellValue(entry.notes ?? ''),           // ✅ notes اختياري
      ]);
    }
    sheet.appendRow([
      TextCellValue(''),
      TextCellValue(''),
      TextCellValue('الإجمالي'),
      TextCellValue(''),
      DoubleCellValue(entry.totalDebit),
      DoubleCellValue(entry.totalCredit),
      TextCellValue(''),
      TextCellValue(''),
    ]);

    final bytes = excel.save();
    if (bytes == null) throw Exception('فشل إنشاء ملف Excel');
    await file.writeAsBytes(bytes, flush: true);
    return file.path;
  }

  void _writeHeader(Sheet sheet) {
    sheet.appendRow([
      TextCellValue('التاريخ'),
      TextCellValue('المرجع'),
      TextCellValue('الحساب'),
      TextCellValue('البيان'),
      TextCellValue('مدين'),
      TextCellValue('دائن'),
      TextCellValue('وصف القيد'),
      TextCellValue('ملاحظات'),
    ]);
  }
}
