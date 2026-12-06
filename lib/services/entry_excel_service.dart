import 'dart:io';
import 'package:excel/excel.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import '../models/journal_entry.dart';

class EntryExcelService {
  static const _fileName = 'entries.xlsx';
  static const _sheetName = 'Entries';

  /// المجلد الافتراضي: <app documents>/accounting
  Future<Directory> defaultDir() async {
    final dir = await getApplicationDocumentsDirectory();
    return Directory(p.join(dir.path, 'accounting'));
  }

  /// اختيار مجلد هدف مخصص (null إن أُلغي)
  Future<String?> pickTargetFolder() async {
    return FilePicker.platform.getDirectoryPath(
      dialogTitle: 'اختر مجلد حفظ القيود',
    );
  }

  /// المسار الكامل للملف: المجلد المخصص إن وُجد وإلا الافتراضي
  Future<File> _file({String? customDir}) async {
    final dirPath = customDir?.trim();
    Directory dir;
    if (dirPath != null && dirPath.isNotEmpty) {
      dir = Directory(dirPath);
    } else {
      dir = await defaultDir();
    }
    if (!await dir.exists()) await dir.create(recursive: true);
    return File(p.join(dir.path, _fileName));
  }

  /// المجلد الفعلي المستخدم (لعرضه في الإعدادات)
  Future<String> effectiveFolder({String? customDir}) async {
    final f = await _file(customDir: customDir);
    return p.dirname(f.path);
  }

  Future<String> appendEntry(
    JournalEntry entry, {
    Map<String, String>? accountLabels,
    String? customDir,
  }) async {
    final file = await _file(customDir: customDir);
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
      final accountText = accountLabels?[l.accountId] ?? l.accountId;
      sheet.appendRow([
        TextCellValue(dateStr),
        TextCellValue(entry.reference),
        TextCellValue(accountText),
        TextCellValue(l.description ?? ''),
        DoubleCellValue(l.debit),
        DoubleCellValue(l.credit),
        TextCellValue(entry.description),
        TextCellValue(entry.notes ?? ''),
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
