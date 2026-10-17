import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:excel/excel.dart';
import 'package:stockmind_ai/core/services/file_analysis_service.dart';

void main() {
  group('FileAnalysisService Tests', () {
    test('Parses CSV bytes accurately', () async {
      final csvString = "المنتج,المبيعات,الكمية,المنطقة\nشاشة,1500,3,الوسطى\nجوال,2500,5,الغربية\nسماعة,400,2,الشرقية\n";
      final bytes = utf8.encode(csvString);

      final result = await FileAnalysisService.analyzeFile(
        bytes: bytes,
        fileName: 'test_sales.csv',
      );

      expect(result.totalRows, 3);
      expect(result.totalColumns, 4);
      expect(result.headers, ['المنتج', 'المبيعات', 'الكمية', 'المنطقة']);
      expect(result.columnTypes['المبيعات'], 'numeric');
      expect(result.numericSummaries['المبيعات']?.sum, 4400.0);
      expect(result.dataHealthPercentage, 100.0);
      expect(result.aiInsights.isNotEmpty, true);
    });

    test('Parses CSV with UTF-8 BOM smoothly without corrupting first header', () async {
      final bomCsv = "\uFEFFالمنتج,الإيراد\nساعة,850\n";
      final bytes = utf8.encode(bomCsv);

      final result = await FileAnalysisService.analyzeFile(
        bytes: bytes,
        fileName: 'bom_file.csv',
      );

      expect(result.headers.first, 'المنتج');
      expect(result.totalRows, 1);
    });

    test('Parses Excel bytes accurately', () async {
      final excel = Excel.createExcel();
      final sheet = excel['Sheet1'];
      sheet.appendRow([TextCellValue('Product'), TextCellValue('Revenue')]);
      sheet.appendRow([TextCellValue('A'), IntCellValue(100)]);
      sheet.appendRow([TextCellValue('B'), IntCellValue(200)]);
      final bytes = excel.save()!;

      final result = await FileAnalysisService.analyzeFile(
        bytes: bytes,
        fileName: 'test_sheet.xlsx',
      );

      expect(result.totalRows, 2);
      expect(result.headers, ['Product', 'Revenue']);
      expect(result.totalColumns, 2);
      expect(result.numericSummaries['Revenue']?.sum, 300.0);
    });

    test('Skips title banner row in Excel to pick actual headers', () async {
      final excel = Excel.createExcel();
      final sheet = excel['Sheet1'];
      // Row 0: Single cell title banner
      sheet.appendRow([TextCellValue('تقرير المبيعات السنوي')]);
      // Row 1: Actual table headers
      sheet.appendRow([TextCellValue('المنتج'), TextCellValue('المبيعات'), TextCellValue('الكمية')]);
      // Row 2 & 3: Data
      sheet.appendRow([TextCellValue('شاحن'), IntCellValue(120), IntCellValue(10)]);
      sheet.appendRow([TextCellValue('كابل'), IntCellValue(50), IntCellValue(20)]);

      final bytes = excel.save()!;
      final result = await FileAnalysisService.analyzeFile(
        bytes: bytes,
        fileName: 'banner_sheet.xlsx',
      );

      expect(result.headers, ['المنتج', 'المبيعات', 'الكمية']);
      expect(result.totalRows, 2);
      expect(result.numericSummaries['المبيعات']?.sum, 170.0);
    });

    test('Handles sample demo data properly', () {
      final sample = FileAnalysisService.getSampleDemoData();
      expect(sample.totalRows, 10);
      expect(sample.headers.length, 6);
      expect(sample.numericSummaries['المبيعات']?.sum, 115800.0);
    });
  });
}
