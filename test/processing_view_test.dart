import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stockmind_ai/features/analysis/widgets/stockmind_logo_icon.dart';
import 'package:stockmind_ai/features/analysis/widgets/file_processing_view.dart';

void main() {
  group('StockMindLogoIcon & FileProcessingView Tests', () {
    testWidgets('StockMindLogoIcon renders accurately with custom size', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Center(
              child: StockMindLogoIcon(size: 80),
            ),
          ),
        ),
      );

      expect(find.byType(StockMindLogoIcon), findsOneWidget);
      expect(find.byType(CustomPaint), findsWidgets);
    });

    testWidgets('FileProcessingView displays header, progress and steps', (tester) async {
      tester.view.physicalSize = const Size(1200, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      bool isCancelled = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: FileProcessingView(
                fileName: 'financial_records.xlsx',
                fileSizeFormatted: '3.2 MB',
                totalRows: 12000,
                totalColumns: 16,
                progress: 0.65,
                activeStepIndex: 2,
                onCancel: () {
                  isCancelled = true;
                },
              ),
            ),
          ),
        ),
      );

      // Verify presence of title and percentage
      expect(find.text('جاري المعالجة واستخراج الرؤى الذكية'), findsOneWidget);
      expect(find.text('جاري معالجة البيانات (65%)'), findsOneWidget);
      expect(find.text('financial_records.xlsx'), findsOneWidget);
      expect(find.text('إلغاء المعالجة'), findsOneWidget);

      // Tap Cancel button
      final cancelBtn = find.text('إلغاء المعالجة');
      await tester.ensureVisible(cancelBtn);
      await tester.tap(cancelBtn);
      await tester.pump();
      expect(isCancelled, isTrue);
    });

    testWidgets('FileProcessingView renders cleanly on narrow mobile screen (360px) in RTL with zero overflow', (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        const MaterialApp(
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: Scaffold(
              body: SingleChildScrollView(
                child: FileProcessingView(
                  fileName: 'sssa.xlsx',
                  fileSizeFormatted: '163.2 KB',
                  totalRows: 1500,
                  totalColumns: 16,
                  progress: 0.44,
                  activeStepIndex: 1,
                  onCancel: _dummyCancel,
                ),
              ),
            ),
          ),
        ),
      );

      // Verify no overflow exception was thrown
      expect(tester.takeException(), isNull);

      // Verify content
      expect(find.text('جاري المعالجة...'), findsOneWidget);
      expect(find.text('StockMind AI'), findsOneWidget);
      expect(find.textContaining('sssa.xlsx'), findsOneWidget);
      expect(find.text('44% مكتمل'), findsOneWidget);
      expect(find.text('إلغاء المعالجة'), findsOneWidget);
    });
  });
}

void _dummyCancel() {}
