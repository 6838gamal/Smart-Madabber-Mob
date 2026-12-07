import 'dart:io';
import 'dart:typed_data';
import 'package:excel/excel.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import '../models/journal_entry.dart';

class EntryExcelService {
  static const _fileName = 'entries.xlsx';
  static const _sheetName = 'Entries';

  /// المجلد الافتراضي
  Future<Directory> defaultDir() async {
    final dir = await getApplicationDocumentsDirectory();
    return Directory(p.join(dir.path, 'accounting'));
  }

  /// اختيار مجلد هدف
  Future<String?> pickTargetFolder() async {
    if (kIsWeb) return null;
    return FilePicker.platform.getDirectoryPath(
      dialogTitle: 'اختر مجلد حفظ القيود',
    );
  }

  /// يبني ملف Excel في الذاكرة (نفس منطقك الحالي)
  Future<Uint8List> _buildExcelBytes(
    JournalEntry entry, {
    Map<String, String>? accountLabels,
    Uint8List? existingBytes,
  }) async {
    Excel excel;
    Sheet sheet;

    if (existingBytes != null) {
      excel = Excel.decodeBytes(existingBytes);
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
    return Uint8List.fromList(bytes);
  }

  /// حفظ القيد — يختار الطريقة المناسبة حسب المسار
  Future<String> appendEntry(
    JournalEntry entry, {
    Map<String, String>? accountLabels,
    String? customDir,
  }) async {
    // ── الحالة 1: مجلد افتراضي (مسار حقيقي دائمًا) ──
    if (customDir == null || customDir.trim().isEmpty) {
      final dir = await defaultDir();
      if (!await dir.exists()) await dir.create(recursive: true);
      final file = File(p.join(dir.path, _fileName));

      final existing = await file.exists() ? await file.readAsBytes() : null;
      final bytes = await _buildExcelBytes(
        entry,
        accountLabels: accountLabels,
        existingBytes: existing,
      );
      await file.writeAsBytes(bytes, flush: true);
      return file.path;
    }

    // ── الحالة 2: مسار حقيقي (Desktop / iOS / Android قديم) ──
    if (!customDir.startsWith('content://')) {
      final dir = Directory(customDir);
      if (!await dir.exists()) await dir.create(recursive: true);
      final file = File(p.join(dir.path, _fileName));

      final existing = await file.exists() ? await file.readAsBytes() : null;
      final bytes = await _buildExcelBytes(
        entry,
        accountLabels: accountLabels,
        existingBytes: existing,
      );
      await file.writeAsBytes(bytes, flush: true);
      return file.path;
    }

    // ── الحالة 3: URI على Android (content://) ──
    // لا يمكن القراءة/الكتابة مباشرة → نستخدم saveFile() لكل قيد
    // هذا يفتح نافذة "حفظ باسم" ويضمن نجاح الحفظ دائمًا
    final bytes = await _buildExcelBytes(
      entry,
      accountLabels: accountLabels,
      existingBytes: null,  // ⚠️ لا يمكن دمج مع ملف سابق عبر SAF
    );

    final savedPath = await FilePicker.platform.saveFile(
      dialogTitle: 'حفظ ملف القيود',
      fileName: _fileName,
      bytes: bytes,
    );

    if (savedPath == null) {
      throw Exception('لم يتم اختيار مكان الحفظ');
    }
    return savedPath;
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
