import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:excel/excel.dart';
import 'package:stockmind_ai/core/services/file_analysis_service.dart';

void main() {
  test('Test various excel cell types decoding', () async {
    final excel = Excel.createExcel();
    final sheet = excel['Sheet1'];

    // Headers
    sheet.appendRow([
      TextCellValue('المنتج'),
      TextCellValue('المبيعات'),
      TextCellValue('الكمية'),
      TextCellValue('النسبة'),
      TextCellValue('تاريخ الطلب'),
    ]);

    // Data rows
    sheet.appendRow([
      TextCellValue('جوال Pro'),
      DoubleCellValue(3500.50),
      IntCellValue(4),
      DoubleCellValue(0.15),
      DateCellValue(year: 2026, month: 5, day: 12),
    ]);

    sheet.appendRow([
      TextCellValue('لابتوب Ultra'),
      DoubleCellValue(7200.00),
      IntCellValue(2),
      DoubleCellValue(0.20),
      DateCellValue(year: 2026, month: 5, day: 14),
    ]);

    final bytes = excel.save()!;

    final result = await FileAnalysisService.analyzeFile(
      bytes: bytes,
      fileName: 'sales_test.xlsx',
    );

    expect(result.totalRows, 2);
    expect(result.totalColumns, 5);
    expect(result.headers[0], 'المنتج');
    expect(result.headers[1], 'المبيعات');
    expect(result.rows[0][0], 'جوال Pro');
    expect(result.columnTypes['المبيعات'], 'numeric');
    expect(result.numericSummaries['المبيعات']?.sum, 10700.50);
  });

  test('Test semicolon-separated CSV and comma-separated CSV', () async {
    final semicolonCsv = "الفرع;الإيرادات;التقييم\nالرياض;50000;4.8\nجدة;35000;4.5";
    final bytes = utf8.encode(semicolonCsv);

    final result = await FileAnalysisService.analyzeFile(
      bytes: bytes,
      fileName: 'branches.csv',
    );

    expect(result.totalRows, 2);
    expect(result.totalColumns, 3);
    expect(result.headers, ['الفرع', 'الإيرادات', 'التقييم']);
    expect(result.numericSummaries['الإيرادات']?.sum, 85000.0);
  });
}
