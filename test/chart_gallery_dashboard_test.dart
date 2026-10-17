import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stockmind_ai/features/analysis/widgets/chart_gallery_dashboard.dart';

void main() {
  testWidgets('ChartGalleryDashboard renders all components on 360px mobile screen with zero overflow',
      (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: ChartGalleryDashboard(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Verify Header
    expect(find.text('StockMind AI'), findsOneWidget);
    expect(find.text('Overview'), findsOneWidget);
    expect(find.text('اكتمل التحليل'), findsWidgets);

    // Verify Overview Header Section
    expect(find.text('لوحة نتائج التحليل'), findsOneWidget);
    expect(find.text('تحليل جديد'), findsOneWidget);
    expect(find.text('تصدير التقرير'), findsOneWidget);

    // Verify KPIs Grid
    expect(find.text('إجمالي المبيعات'), findsOneWidget);
    expect(find.text('الكمية المباعة'), findsOneWidget);
    expect(find.text('مجمل الربح'), findsWidgets);
    expect(find.text('هامش مجمل الربح'), findsOneWidget);

    // Verify Sales Trend Card (Attached figure)
    expect(find.text('اتجاه المبيعات'), findsWidgets);
    expect(find.text('أعلى ذروة بيع (يونيو):'), findsOneWidget);
    expect(find.text('شهري'), findsOneWidget);
    expect(find.text('أسبوعي'), findsOneWidget);

    // Verify 18 Models Section Header & Chips
    expect(find.text('معرض الرسوم البيانية (18 نموذجاً)'), findsOneWidget);
    expect(find.text('الكل (18)'), findsOneWidget);
    expect(find.text('الزمنية'), findsOneWidget);
    expect(find.text('المقارنة'), findsOneWidget);
    expect(find.text('المساهمة'), findsOneWidget);
    expect(find.text('العلاقات'), findsOneWidget);
    expect(find.text('المتقدمة'), findsOneWidget);

    // Verify Bottom Navigation items (Arabic)
    expect(find.text('التحليل'), findsOneWidget);
    expect(find.text('المبيعات'), findsWidgets);
    expect(find.text('المخزون'), findsOneWidget);
    expect(find.text('التنبيهات'), findsOneWidget);
    expect(find.text('المزيد'), findsOneWidget);
  });
}
