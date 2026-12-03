import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart' as intl;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../../features/analysis/models/dashboard_chart_data.dart';
import '../../features/analysis/widgets/stockmind_logo_icon.dart';
import '../../features/dashboard/widgets/charts/backend_chart_spec.dart';
import '../../features/smart_analyst/models/smart_analyst_models.dart';
import '../models/analysis_result_model.dart';
import '../models/backend_analysis_result.dart';

class _PdfFonts {
  final pw.Font regular;
  final pw.Font bold;

  const _PdfFonts({required this.regular, required this.bold});
}

/// Branded PDF generator and preview helper for StockMind AI reports
/// (Analysis Dashboard + Charts, and Smart Analyst conversations).
class PdfReportService {
  PdfReportService._();

  static _PdfFonts? _cachedFonts;
  static pw.MemoryImage? _cachedLogo;

  // Brand palette aligned with the StockMind AI UI
  static const PdfColor _emeraldDark = PdfColor.fromInt(0xFF005B41);
  static const PdfColor _tealBrand = PdfColor.fromInt(0xFF0F766E);
  static const PdfColor _slateDark = PdfColor.fromInt(0xFF0F172A);
  static const PdfColor _slateText = PdfColor.fromInt(0xFF334155);
  static const PdfColor _mutedText = PdfColor.fromInt(0xFF64748B);
  static const PdfColor _surfaceLight = PdfColor.fromInt(0xFFF8FAFC);
  static const PdfColor _borderColor = PdfColor.fromInt(0xFFE2E8F0);
  static const PdfColor _emeraldSoft = PdfColor.fromInt(0xFFECFDF5);
  static const PdfColor _emeraldBorder = PdfColor.fromInt(0xFFA7F3D0);
  static const PdfColor _blueSoft = PdfColor.fromInt(0xFFEFF6FF);
  static const PdfColor _blueAccent = PdfColor.fromInt(0xFF0284C7);
  static const PdfColor _roseSoft = PdfColor.fromInt(0xFFFFF1F2);
  static const PdfColor _roseAccent = PdfColor.fromInt(0xFFDC2626);
  static const PdfColor _amberSoft = PdfColor.fromInt(0xFFFFFBEB);
  static const PdfColor _amberAccent = PdfColor.fromInt(0xFFD97706);

  static const List<PdfColor> _seriesPalette = [
    PdfColor.fromInt(0xFF0F766E),
    PdfColor.fromInt(0xFF0284C7),
    PdfColor.fromInt(0xFF10B981),
    PdfColor.fromInt(0xFF6366F1),
    PdfColor.fromInt(0xFFF59E0B),
    PdfColor.fromInt(0xFFEC4899),
  ];

  static Future<_PdfFonts> _loadFonts() async {
    if (_cachedFonts != null) return _cachedFonts!;
    final regular = await PdfGoogleFonts.cairoRegular();
    final bold = await PdfGoogleFonts.cairoBold();
    _cachedFonts = _PdfFonts(regular: regular, bold: bold);
    return _cachedFonts!;
  }

  static Future<pw.MemoryImage?> _loadLogo() async {
    if (_cachedLogo != null) return _cachedLogo;
    final bytes = await StockMindLogoIcon.renderPngBytes(size: 192);
    if (bytes == null || bytes.isEmpty) return null;
    _cachedLogo = pw.MemoryImage(bytes);
    return _cachedLogo;
  }

  static String _nowLabel() {
    return intl.DateFormat('yyyy/MM/dd • HH:mm', 'en_US').format(DateTime.now());
  }

  static String _sanitizePdfFileName(String rawName, String suffix) {
    final base = rawName.trim().isEmpty ? 'stockmind_report' : rawName.trim();
    final withoutExt = base.replaceAll(RegExp(r'\.[^.]+$'), '');
    final safe = withoutExt.replaceAll(RegExp(r'[\\/:*?"<>|]+'), '_');
    return '${safe}_$suffix.pdf';
  }

  static String _formatNumber(num value, {int decimals = 0}) {
    final rounded = decimals == 0 && value == value.roundToDouble()
        ? value.toInt().toString()
        : value.toStringAsFixed(decimals);
    return rounded.replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ',');
  }

  static String _formatDoubleSmart(double value) {
    return _formatNumber(
      value,
      decimals: value == value.roundToDouble() ? 0 : 2,
    );
  }

  // ===========================================================================
  // PUBLIC PREVIEW DIALOGS
  // ===========================================================================

  static Future<void> showDashboardReportPreview(
    BuildContext context, {
    required String fileName,
    BackendDashboardData? backendDashboard,
    BackendAnalysisResult? backendAnalysis,
    DashboardChartData? chartData,
    AnalysisResultModel? result,
    String reportTitle = 'التقرير التنفيذي للتحليل والرسوم البيانية',
  }) async {
    await _openPreviewDialog(
      context,
      dialogTitle: reportTitle,
      fileName: fileName,
      pdfFileName: _sanitizePdfFileName(fileName, 'report'),
      buildPdf: (_) => buildDashboardReportPdf(
        fileName: fileName,
        backendDashboard: backendDashboard,
        backendAnalysis: backendAnalysis,
        chartData: chartData,
        result: result,
        reportTitle: reportTitle,
      ),
    );
  }

  static Future<void> showSmartAnalystReportPreview(
    BuildContext context, {
    required String fileName,
    required String sessionTitle,
    required List<AnalystChatMessage> messages,
    AnalystDataSourceContext? contextData,
  }) async {
    await _openPreviewDialog(
      context,
      dialogTitle: 'تقرير محادثة المحلل الذكي (PDF)',
      fileName: fileName,
      pdfFileName: _sanitizePdfFileName(fileName, 'smart_analyst'),
      buildPdf: (_) => buildSmartAnalystReportPdf(
        fileName: fileName,
        sessionTitle: sessionTitle,
        messages: messages,
        contextData: contextData,
      ),
    );
  }

  static Future<void> _openPreviewDialog(
    BuildContext context, {
    required String dialogTitle,
    required String fileName,
    required String pdfFileName,
    required Future<Uint8List> Function(PdfPageFormat format) buildPdf,
  }) async {
    if (!context.mounted) return;
    await showDialog<void>(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: Dialog(
          insetPadding: const EdgeInsets.all(20),
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          clipBehavior: Clip.antiAlias,
          child: SizedBox(
            width: 860,
            height: 700,
            child: Column(
              children: [
                // Branded Preview Top Bar
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 12,
                  ),
                  decoration: const BoxDecoration(
                    color: Color(0xFF0F172A),
                  ),
                  child: Row(
                    children: [
                      const StockMindLogoIcon(size: 34, borderRadius: 8),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              dialogTitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              'StockMind AI • $fileName',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Color(0xFF94A3B8),
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(ctx).pop(),
                        icon: const Icon(Icons.close_rounded, color: Colors.white),
                        tooltip: 'إغلاق',
                      ),
                    ],
                  ),
                ),

                // Interactive PDF Preview + Print / Save / Share actions
                Expanded(
                  child: PdfPreview(
                    build: buildPdf,
                    initialPageFormat: PdfPageFormat.a4,
                    pdfFileName: pdfFileName,
                    maxPageWidth: 720,
                    canChangePageFormat: false,
                    canChangeOrientation: false,
                    canDebug: false,
                    allowPrinting: true,
                    allowSharing: true,
                    actionBarTheme: const PdfActionBarTheme(
                      backgroundColor: Color(0xFF005B41),
                      iconColor: Colors.white,
                    ),
                    loadingWidget: const Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CircularProgressIndicator(color: Color(0xFF005B41)),
                          SizedBox(height: 12),
                          Text(
                            'جاري تصميم وتجهيز ملف PDF بشعار المشروع...',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF334155),
                            ),
                          ),
                        ],
                      ),
                    ),
                    onError: (context, error) => Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.error_outline_rounded,
                              size: 42,
                              color: Color(0xFFDC2626),
                            ),
                            const SizedBox(height: 10),
                            const Text(
                              'تعذر إنشاء معاينة PDF',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF0F172A),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              error.toString(),
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFF64748B),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ===========================================================================
  // 1. DASHBOARD & CHARTS PDF BUILDER
  // ===========================================================================

  static Future<Uint8List> buildDashboardReportPdf({
    required String fileName,
    BackendDashboardData? backendDashboard,
    BackendAnalysisResult? backendAnalysis,
    DashboardChartData? chartData,
    AnalysisResultModel? result,
    String reportTitle = 'التقرير التنفيذي للتحليل والرسوم البيانية',
  }) async {
    final fonts = await _loadFonts();
    final logo = await _loadLogo();
    final effectiveChartData = chartData ?? DashboardChartData.fromResult(result);
    final generatedAt = _nowLabel();

    final doc = pw.Document(
      title: '$reportTitle - $fileName',
      author: 'StockMind AI',
      creator: 'StockMind AI Platform',
    );

    doc.addPage(
      pw.MultiPage(
        pageTheme: _buildPageTheme(fonts),
        header: (context) => context.pageNumber == 1
            ? pw.SizedBox()
            : _buildRunningHeader(
                logo: logo,
                title: reportTitle,
                fileName: fileName,
              ),
        footer: _buildPageFooter,
        build: (context) {
          final widgets = <pw.Widget>[
            _buildBrandBanner(
              logo: logo,
              title: reportTitle,
              subtitle:
                  'تقرير تحليلي تنفيذي مدعوم بالرسوم البيانية والمؤشرات التشغيلية',
              fileName: fileName,
              generatedAt: generatedAt,
            ),
            pw.SizedBox(height: 14),
            _buildDashboardMetadataStrip(
              fileName: fileName,
              backendDashboard: backendDashboard,
              chartData: effectiveChartData,
            ),
            pw.SizedBox(height: 14),
            _buildSectionTitle('المؤشرات المالية والتشغيلية الرئيسية'),
            pw.SizedBox(height: 8),
            _buildDashboardKpiGrid(
              backendDashboard: backendDashboard,
              chartData: effectiveChartData,
            ),
            pw.SizedBox(height: 16),
          ];

          // Top Products Table
          final topProductsWidget = _buildTopProductsSection(
            backendDashboard: backendDashboard,
            chartData: effectiveChartData,
          );
          if (topProductsWidget != null) {
            widgets.addAll([
              _buildSectionTitle('أفضل المنتجات أداءً'),
              pw.SizedBox(height: 8),
              topProductsWidget,
              pw.SizedBox(height: 16),
            ]);
          }

          // Charts Section (Backend charts or fallback preview charts)
          final charts = backendDashboard?.charts ?? const <BackendChartSpec>[];
          if (charts.isNotEmpty) {
            widgets.addAll([
              _buildSectionTitle(
                'الرسوم البيانية والتحليلات البصرية (${charts.length})',
              ),
              pw.SizedBox(height: 8),
              for (final chart in charts) ...[
                _buildBackendChartCard(chart),
                pw.SizedBox(height: 12),
              ],
            ]);
          } else {
            widgets.addAll([
              _buildSectionTitle('الرسوم البيانية والتحليلات البصرية'),
              pw.SizedBox(height: 8),
              _buildPreviewChartsSection(effectiveChartData),
              pw.SizedBox(height: 14),
            ]);
          }

          // Inventory Summary
          final inventoryWidget = _buildInventorySection(
            backendDashboard: backendDashboard,
            backendAnalysis: backendAnalysis,
            chartData: effectiveChartData,
          );
          if (inventoryWidget != null) {
            widgets.addAll([
              _buildSectionTitle('ملخص حالة المخزون'),
              pw.SizedBox(height: 8),
              inventoryWidget,
              pw.SizedBox(height: 14),
            ]);
          }

          // Alerts & Recommendations
          final alertsAndRecs = _buildAlertsAndRecommendationsSection(
            backendDashboard: backendDashboard,
            chartData: effectiveChartData,
          );
          widgets.addAll([
            _buildSectionTitle('التنبيهات والتوصيات الذكية'),
            pw.SizedBox(height: 8),
            ...alertsAndRecs,
            pw.SizedBox(height: 14),
          ]);

          // Data Quality Card
          widgets.addAll([
            _buildSectionTitle('جودة البيانات وسلامة الملف'),
            pw.SizedBox(height: 8),
            _buildDataQualitySection(
              backendDashboard: backendDashboard,
              chartData: effectiveChartData,
            ),
          ]);

          return widgets;
        },
      ),
    );

    return doc.save();
  }

  // ===========================================================================
  // 2. SMART ANALYST CONVERSATION PDF BUILDER
  // ===========================================================================

  static Future<Uint8List> buildSmartAnalystReportPdf({
    required String fileName,
    required String sessionTitle,
    required List<AnalystChatMessage> messages,
    AnalystDataSourceContext? contextData,
  }) async {
    final fonts = await _loadFonts();
    final logo = await _loadLogo();
    final generatedAt = _nowLabel();
    const reportTitle = 'تقرير محادثة المحلل الذكي';

    final doc = pw.Document(
      title: '$reportTitle - $fileName',
      author: 'StockMind AI',
      creator: 'StockMind AI Platform',
    );

    doc.addPage(
      pw.MultiPage(
        pageTheme: _buildPageTheme(fonts),
        header: (context) => context.pageNumber == 1
            ? pw.SizedBox()
            : _buildRunningHeader(
                logo: logo,
                title: reportTitle,
                fileName: fileName,
              ),
        footer: _buildPageFooter,
        build: (context) {
          final widgets = <pw.Widget>[
            _buildBrandBanner(
              logo: logo,
              title: reportTitle,
              subtitle:
                  'توثيق الأسئلة والاستنتاجات والأدلة الرقمية المستخرجة من الملف',
              fileName: fileName,
              generatedAt: generatedAt,
            ),
            pw.SizedBox(height: 12),
            _buildAnalystSessionMetaCard(
              sessionTitle: sessionTitle,
              messageCount: messages.length,
              contextData: contextData,
            ),
            pw.SizedBox(height: 14),
            _buildSectionTitle('سجل المحادثة والاستدلال التحليلي'),
            pw.SizedBox(height: 8),
          ];

          for (final message in messages) {
            widgets.add(_buildAnalystMessageCard(message, messages.length));
            widgets.add(pw.SizedBox(height: 10));
          }

          return widgets;
        },
      ),
    );

    return doc.save();
  }

  // ===========================================================================
  // SHARED PAGE THEME, HEADER & FOOTER
  // ===========================================================================

  static pw.PageTheme _buildPageTheme(_PdfFonts fonts) {
    return pw.PageTheme(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.fromLTRB(26, 24, 26, 28),
      textDirection: pw.TextDirection.rtl,
      theme: pw.ThemeData.withFont(
        base: fonts.regular,
        bold: fonts.bold,
      ),
    );
  }

  static pw.Widget _buildLogoWidget(pw.MemoryImage? logo, double size) {
    if (logo != null) {
      return pw.ClipRRect(
        horizontalRadius: size * 0.24,
        verticalRadius: size * 0.24,
        child: pw.Image(logo, width: size, height: size),
      );
    }
    return pw.Container(
      width: size,
      height: size,
      alignment: pw.Alignment.center,
      decoration: pw.BoxDecoration(
        color: _tealBrand,
        borderRadius: pw.BorderRadius.circular(size * 0.24),
      ),
      child: pw.Text(
        'SM',
        style: pw.TextStyle(
          color: PdfColors.white,
          fontWeight: pw.FontWeight.bold,
          fontSize: size * 0.38,
        ),
      ),
    );
  }

  static pw.Widget _buildBrandBanner({
    required pw.MemoryImage? logo,
    required String title,
    required String subtitle,
    required String fileName,
    required String generatedAt,
  }) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(14),
      decoration: pw.BoxDecoration(
        color: _slateDark,
        borderRadius: pw.BorderRadius.circular(12),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.stretch,
        children: [
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.center,
            children: [
              _buildLogoWidget(logo, 44),
              pw.SizedBox(width: 12),
              pw.Expanded(
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      'StockMind AI  •  منصة التحليلات الذكية',
                      style: pw.TextStyle(
                        color: const PdfColor.fromInt(0xFF34D399),
                        fontSize: 9.5,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.SizedBox(height: 2),
                    pw.Text(
                      title,
                      style: pw.TextStyle(
                        color: PdfColors.white,
                        fontSize: 15,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.SizedBox(height: 2),
                    pw.Text(
                      subtitle,
                      style: const pw.TextStyle(
                        color: PdfColor.fromInt(0xFFCBD5E1),
                        fontSize: 9,
                      ),
                    ),
                  ],
                ),
              ),
              pw.SizedBox(width: 10),
              pw.Container(
                padding: const pw.EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: pw.BoxDecoration(
                  color: const PdfColor.fromInt(0xFF1E293B),
                  borderRadius: pw.BorderRadius.circular(8),
                  border: pw.Border.all(
                    color: const PdfColor.fromInt(0xFF334155),
                  ),
                ),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      'الملف: $fileName',
                      style: pw.TextStyle(
                        color: PdfColors.white,
                        fontSize: 8.5,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.SizedBox(height: 2),
                    pw.Text(
                      generatedAt,
                      style: const pw.TextStyle(
                        color: PdfColor.fromInt(0xFF94A3B8),
                        fontSize: 8,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildRunningHeader({
    required pw.MemoryImage? logo,
    required String title,
    required String fileName,
  }) {
    return pw.Container(
      margin: const pw.EdgeInsets.only(bottom: 10),
      padding: const pw.EdgeInsets.only(bottom: 6),
      decoration: const pw.BoxDecoration(
        border: pw.Border(
          bottom: pw.BorderSide(color: _borderColor, width: 0.8),
        ),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Row(
            children: [
              _buildLogoWidget(logo, 20),
              pw.SizedBox(width: 6),
              pw.Text(
                'StockMind AI  |  $title',
                style: pw.TextStyle(
                  fontSize: 8.5,
                  fontWeight: pw.FontWeight.bold,
                  color: _slateDark,
                ),
              ),
            ],
          ),
          pw.Text(
            fileName,
            style: const pw.TextStyle(fontSize: 8, color: _mutedText),
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildPageFooter(pw.Context context) {
    return pw.Container(
      margin: const pw.EdgeInsets.only(top: 10),
      padding: const pw.EdgeInsets.only(top: 6),
      decoration: const pw.BoxDecoration(
        border: pw.Border(
          top: pw.BorderSide(color: _borderColor, width: 0.8),
        ),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            'StockMind AI • تقرير معتمد على بيانات الملف',
            style: const pw.TextStyle(fontSize: 8, color: _mutedText),
          ),
          pw.Text(
            'صفحة ${context.pageNumber} من ${context.pagesCount}',
            style: pw.TextStyle(
              fontSize: 8,
              fontWeight: pw.FontWeight.bold,
              color: _slateText,
            ),
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildSectionTitle(String title) {
    return pw.Row(
      children: [
        pw.Container(
          width: 4,
          height: 15,
          decoration: pw.BoxDecoration(
            color: _emeraldDark,
            borderRadius: pw.BorderRadius.circular(2),
          ),
        ),
        pw.SizedBox(width: 7),
        pw.Text(
          title,
          style: pw.TextStyle(
            fontSize: 12,
            fontWeight: pw.FontWeight.bold,
            color: _slateDark,
          ),
        ),
      ],
    );
  }

  // ===========================================================================
  // DASHBOARD SECTIONS
  // ===========================================================================

  static pw.Widget _buildDashboardMetadataStrip({
    required String fileName,
    required BackendDashboardData? backendDashboard,
    required DashboardChartData chartData,
  }) {
    final rowsVal = backendDashboard?.dataset['rows'] is num
        ? _formatNumber(backendDashboard!.dataset['rows'] as num)
        : _formatNumber(chartData.totalRows);
    final colsVal = backendDashboard?.dataset['columns_count'] is num
        ? _formatNumber(backendDashboard!.dataset['columns_count'] as num)
        : _formatNumber(chartData.totalColumns);
    String period = chartData.dateRangeFormatted;
    if (backendDashboard != null) {
      final trend = backendDashboard.chart('sales_trend');
      if (trend != null && trend.labels.isNotEmpty) {
        period = trend.labels.length == 1
            ? trend.labels.first
            : '${trend.labels.first} - ${trend.labels.last}';
      } else {
        period = 'غير محددة';
      }
    }

    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: pw.BoxDecoration(
        color: _surfaceLight,
        borderRadius: pw.BorderRadius.circular(8),
        border: pw.Border.all(color: _borderColor),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          _buildMetaChip('اسم الملف', fileName),
          _buildMetaChip('الصفوف المحللة', '$rowsVal صف'),
          _buildMetaChip('الأعمدة', '$colsVal عمود'),
          _buildMetaChip('الفترة الزمنية', period),
        ],
      ),
    );
  }

  static pw.Widget _buildMetaChip(String label, String value) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          label,
          style: const pw.TextStyle(fontSize: 7.5, color: _mutedText),
        ),
        pw.SizedBox(height: 1),
        pw.Text(
          value,
          style: pw.TextStyle(
            fontSize: 9,
            fontWeight: pw.FontWeight.bold,
            color: _slateDark,
          ),
        ),
      ],
    );
  }

  static String _metricDisplayValue(
    BackendDashboardData? dashboard,
    String key,
    String fallback,
  ) {
    if (dashboard == null) return fallback;
    final metric = dashboard.metric(key);
    final value = metric?['value'];
    if (value is! num) return 'غير متاح';
    final formatted = _formatNumber(
      value,
      decimals: value == value.roundToDouble() ? 0 : 2,
    );
    return metric?['unit']?.toString() == 'percentage'
        ? '$formatted%'
        : formatted;
  }

  static String _metricDisplayUnit(
    BackendDashboardData? dashboard,
    String key,
    String fallback,
  ) {
    if (dashboard == null) return fallback;
    final metric = dashboard.metric(key);
    if (metric == null) return '';
    final unit = metric['unit']?.toString() ?? '';
    if (unit == 'quantity') return 'كمية';
    if (unit == 'count') return 'عدد';
    if (unit == 'amount') return 'مبلغ';
    if (unit == 'percentage') return '';
    return unit;
  }

  static pw.Widget _buildDashboardKpiGrid({
    required BackendDashboardData? backendDashboard,
    required DashboardChartData chartData,
  }) {
    final kpis = [
      (
        'إجمالي المبيعات المحققة',
        _metricDisplayValue(
          backendDashboard,
          'total_sales',
          chartData.kpiTotalSalesFormatted,
        ),
        _metricDisplayUnit(backendDashboard, 'total_sales', 'ر.س'),
        _tealBrand,
      ),
      (
        'الكمية الإجمالية المباعة',
        _metricDisplayValue(
          backendDashboard,
          'total_quantity_sold',
          chartData.kpiQuantitySoldFormatted,
        ),
        _metricDisplayUnit(backendDashboard, 'total_quantity_sold', 'قطعة'),
        _blueAccent,
      ),
      (
        'مجمل الربح التقديري',
        _metricDisplayValue(
          backendDashboard,
          'profit',
          chartData.kpiGrossProfitFormatted,
        ),
        _metricDisplayUnit(backendDashboard, 'profit', 'ر.س'),
        _emeraldDark,
      ),
      (
        'هامش الربح',
        _metricDisplayValue(
          backendDashboard,
          'gross_margin_percentage',
          chartData.kpiGrossMarginFormatted,
        ),
        '',
        const PdfColor.fromInt(0xFF7C3AED),
      ),
    ];

    return pw.Row(
      children: [
        for (var i = 0; i < kpis.length; i++) ...[
          pw.Expanded(
            child: pw.Container(
              padding: const pw.EdgeInsets.all(10),
              decoration: pw.BoxDecoration(
                color: PdfColors.white,
                borderRadius: pw.BorderRadius.circular(8),
                border: pw.Border.all(color: _borderColor),
              ),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Container(
                    width: 24,
                    height: 3,
                    decoration: pw.BoxDecoration(
                      color: kpis[i].$4,
                      borderRadius: pw.BorderRadius.circular(2),
                    ),
                  ),
                  pw.SizedBox(height: 6),
                  pw.Text(
                    kpis[i].$1,
                    style: const pw.TextStyle(fontSize: 8, color: _mutedText),
                  ),
                  pw.SizedBox(height: 4),
                  pw.Text(
                    kpis[i].$3.isEmpty
                        ? kpis[i].$2
                        : '${kpis[i].$2} ${kpis[i].$3}',
                    style: pw.TextStyle(
                      fontSize: 12,
                      fontWeight: pw.FontWeight.bold,
                      color: _slateDark,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (i < kpis.length - 1) pw.SizedBox(width: 8),
        ],
      ],
    );
  }

  static pw.Widget? _buildTopProductsSection({
    required BackendDashboardData? backendDashboard,
    required DashboardChartData chartData,
  }) {
    final rows = <List<String>>[];
    if (backendDashboard != null) {
      final items = backendDashboard.sectionItems('top_products');
      if (items.isEmpty) return null;
      final rankingValues = items
          .map((item) => item['ranking_value'] is num ? (item['ranking_value'] as num).toDouble() : 0.0)
          .where((v) => v > 0)
          .toList(growable: false);
      final maxRanking = rankingValues.isEmpty
          ? 0.0
          : rankingValues.reduce(math.max);

      for (var i = 0; i < items.length && i < 10; i++) {
        final item = items[i];
        final title = item['title']?.toString() ?? 'منتج غير مسمى';
        final sales = item['sales_amount'] is num
            ? _formatNumber(
                item['sales_amount'] as num,
                decimals: (item['sales_amount'] as num) ==
                        (item['sales_amount'] as num).roundToDouble()
                    ? 0
                    : 2,
              )
            : 'غير متاح';
        final qty = item['quantity_sold'] is num
            ? _formatNumber(item['quantity_sold'] as num)
            : 'غير متاح';
        final ranking = item['ranking_value'] is num
            ? (item['ranking_value'] as num).toDouble()
            : 0.0;
        final share = ranking > 0 && maxRanking > 0
            ? '${(ranking / maxRanking * 100).toStringAsFixed(1)}%'
            : '—';
        rows.add(['${i + 1}', title, sales, qty, share]);
      }
    } else {
      final items = chartData.topPerformingProducts;
      if (items.isEmpty) return null;
      for (var i = 0; i < items.length && i < 10; i++) {
        final item = items[i];
        rows.add([
          '${i + 1}',
          item.name,
          item.revenue,
          item.unitsSold,
          '${(item.shareRatio * 100).toStringAsFixed(0)}%',
        ]);
      }
    }

    return _buildRtlStyledTable(
      headers: const ['#', 'المنتج / الصنف', 'المبيعات', 'الكمية', 'النسبة'],
      rows: rows,
      columnFlexes: const [0.6, 3.0, 1.4, 1.2, 1.0],
      rightAlignedColumns: const {1},
    );
  }

  /// Builds a clean RTL table. Note: `pw.Table` lays out column index 0 on
  /// the left, so this helper reverses header/row/flex order to match RTL.
  static pw.Widget _buildRtlStyledTable({
    required List<String> headers,
    required List<List<String>> rows,
    List<double>? columnFlexes,
    Set<int> rightAlignedColumns = const {},
  }) {
    final reversedHeaders = headers.reversed.toList(growable: false);
    final reversedRows = rows
        .map((r) => r.reversed.toList(growable: false))
        .toList(growable: false);
    final totalCols = headers.length;
    final Map<int, pw.TableColumnWidth>? widths = columnFlexes == null
        ? null
        : {
            for (var i = 0; i < columnFlexes.length; i++)
              i: pw.FlexColumnWidth(columnFlexes[totalCols - 1 - i]),
          };

    return pw.Table(
      border: pw.TableBorder.all(color: _borderColor, width: 0.6),
      columnWidths: widths,
      children: [
        pw.TableRow(
          repeat: true,
          decoration: const pw.BoxDecoration(color: _slateDark),
          children: [
            for (final h in reversedHeaders)
              pw.Padding(
                padding: const pw.EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 6,
                ),
                child: pw.Text(
                  h,
                  textAlign: pw.TextAlign.center,
                  style: pw.TextStyle(
                    color: PdfColors.white,
                    fontSize: 8.5,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ),
          ],
        ),
        for (var i = 0; i < reversedRows.length; i++)
          pw.TableRow(
            decoration: pw.BoxDecoration(
              color: i.isEven ? PdfColors.white : _surfaceLight,
            ),
            children: [
              for (var c = 0; c < reversedRows[i].length; c++)
                pw.Padding(
                  padding: const pw.EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 5,
                  ),
                  child: pw.Text(
                    reversedRows[i][c],
                    textAlign: rightAlignedColumns.contains(totalCols - 1 - c)
                        ? pw.TextAlign.right
                        : pw.TextAlign.center,
                    style: const pw.TextStyle(
                      fontSize: 8.5,
                      color: _slateText,
                    ),
                  ),
                ),
            ],
          ),
      ],
    );
  }

  // ===========================================================================
  // VECTOR CHART RENDERING FOR PDF
  // ===========================================================================

  static String _chartTypeArabicLabel(String chartType) {
    switch (chartType) {
      case 'line':
        return 'رسم خطي';
      case 'area':
        return 'رسم مساحي';
      case 'combo':
        return 'رسم مركب';
      case 'vertical_bar':
      case 'bar':
        return 'أعمدة رأسية';
      case 'horizontal_bar':
        return 'أعمدة أفقية';
      case 'grouped_bar':
        return 'أعمدة مجمعة';
      case 'stacked_bar':
        return 'أعمدة مكدسة';
      case 'stacked_100':
        return 'مكدس 100%';
      case 'donut':
        return 'مخطط حلقي';
      case 'pie':
        return 'مخطط دائري';
      case 'waterfall':
        return 'مخطط الشلال';
      case 'histogram':
        return 'مدرج تكراري';
      case 'pareto':
        return 'تحليل باريتو';
      case 'bullet':
        return 'مخطط الهدف';
      default:
        return 'تحليل بياني';
    }
  }

  static pw.Widget _buildBackendChartCard(BackendChartSpec chart) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(12),
      decoration: pw.BoxDecoration(
        color: PdfColors.white,
        borderRadius: pw.BorderRadius.circular(10),
        border: pw.Border.all(color: _borderColor),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.stretch,
        children: [
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Expanded(
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      chart.title,
                      style: pw.TextStyle(
                        fontSize: 10.5,
                        fontWeight: pw.FontWeight.bold,
                        color: _slateDark,
                      ),
                    ),
                    if (chart.description.trim().isNotEmpty) ...[
                      pw.SizedBox(height: 2),
                      pw.Text(
                        chart.description,
                        style: const pw.TextStyle(
                          fontSize: 8,
                          color: _mutedText,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              pw.SizedBox(width: 8),
              pw.Container(
                padding: const pw.EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 3,
                ),
                decoration: pw.BoxDecoration(
                  color: _emeraldSoft,
                  borderRadius: pw.BorderRadius.circular(6),
                  border: pw.Border.all(color: _emeraldBorder, width: 0.6),
                ),
                child: pw.Text(
                  _chartTypeArabicLabel(chart.chartType),
                  style: pw.TextStyle(
                    fontSize: 7.5,
                    fontWeight: pw.FontWeight.bold,
                    color: _emeraldDark,
                  ),
                ),
              ),
            ],
          ),
          pw.SizedBox(height: 10),
          _buildChartVisualBody(chart),
        ],
      ),
    );
  }

  static pw.Widget _buildChartVisualBody(BackendChartSpec chart) {
    if (chart.chartType == 'line' || chart.chartType == 'area') {
      return _buildLineOrAreaChartVisual(
        labels: chart.labels,
        values: chart.values,
        fillArea: chart.chartType == 'area',
      );
    }
    if (chart.chartType == 'pie' || chart.chartType == 'donut') {
      return _buildPieOrDonutChartVisual(
        labels: chart.labels,
        values: chart.values,
        isDonut: chart.chartType == 'donut',
      );
    }
    if (chart.chartType == 'bullet' && chart.values.length >= 2) {
      return _buildBulletChartVisual(chart);
    }
    if (chart.series.isNotEmpty) {
      return _buildSeriesBarsChartVisual(chart);
    }
    return _buildHorizontalBarsChartVisual(
      labels: chart.labels,
      values: chart.values,
      accentColor: chart.chartType == 'waterfall'
          ? _blueAccent
          : _tealBrand,
    );
  }

  static pw.Widget _buildLineOrAreaChartVisual({
    required List<String> labels,
    required List<double> values,
    required bool fillArea,
  }) {
    if (values.isEmpty) return pw.SizedBox();
    final minVal = values.reduce(math.min);
    final maxVal = values.reduce(math.max);
    final firstLabel = labels.isNotEmpty ? labels.first : '';
    final midLabel = labels.length > 2 ? labels[labels.length ~/ 2] : '';
    final lastLabel = labels.length > 1 ? labels.last : '';

    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.stretch,
      children: [
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(
              'أعلى قيمة: ${_formatDoubleSmart(maxVal)}',
              style: pw.TextStyle(
                fontSize: 7.5,
                fontWeight: pw.FontWeight.bold,
                color: _emeraldDark,
              ),
            ),
            pw.Text(
              'أدنى قيمة: ${_formatDoubleSmart(minVal)}',
              style: const pw.TextStyle(fontSize: 7.5, color: _mutedText),
            ),
          ],
        ),
        pw.SizedBox(height: 4),
        pw.Container(
          height: 92,
          padding: const pw.EdgeInsets.all(6),
          decoration: pw.BoxDecoration(
            color: _surfaceLight,
            borderRadius: pw.BorderRadius.circular(6),
            border: pw.Border.all(color: _borderColor, width: 0.5),
          ),
          child: pw.CustomPaint(
            size: const PdfPoint(480, 80),
            painter: (canvas, size) {
              // Subtle horizontal gridlines
              canvas
                ..setStrokeColor(_borderColor)
                ..setLineWidth(0.5);
              for (var g = 0; g <= 3; g++) {
                final y = 8 + (size.y - 16) * (g / 3);
                canvas
                  ..moveTo(8, y)
                  ..lineTo(size.x - 8, y)
                  ..strokePath();
              }

              final range = (maxVal - minVal).abs() < 1e-9 ? 1.0 : (maxVal - minVal);
              final plotW = size.x - 16;
              final plotH = size.y - 18;
              final count = values.length;
              final pts = <PdfPoint>[];
              for (var i = 0; i < count; i++) {
                final x = count == 1 ? 8 + plotW / 2 : 8 + plotW * (i / (count - 1));
                final normY = (values[i] - minVal) / range;
                final y = 9 + normY * plotH;
                pts.add(PdfPoint(x, y));
              }

              if (fillArea && pts.length >= 2) {
                canvas
                  ..setFillColor(const PdfColor.fromInt(0xFFD1FAE5))
                  ..moveTo(pts.first.x, 8);
                for (final p in pts) {
                  canvas.lineTo(p.x, p.y);
                }
                canvas
                  ..lineTo(pts.last.x, 8)
                  ..closePath()
                  ..fillPath();
              }

              if (pts.length >= 2) {
                canvas
                  ..setStrokeColor(_tealBrand)
                  ..setLineWidth(1.8)
                  ..moveTo(pts.first.x, pts.first.y);
                for (var i = 1; i < pts.length; i++) {
                  canvas.lineTo(pts[i].x, pts[i].y);
                }
                canvas.strokePath();
              }

              for (final p in pts) {
                canvas
                  ..setFillColor(_emeraldDark)
                  ..drawEllipse(p.x, p.y, 2.3, 2.3)
                  ..fillPath();
              }
            },
          ),
        ),
        pw.SizedBox(height: 4),
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(lastLabel, style: const pw.TextStyle(fontSize: 7.5, color: _mutedText)),
            if (midLabel.isNotEmpty)
              pw.Text(midLabel, style: const pw.TextStyle(fontSize: 7.5, color: _mutedText)),
            pw.Text(firstLabel, style: const pw.TextStyle(fontSize: 7.5, color: _mutedText)),
          ],
        ),
      ],
    );
  }

  static pw.Widget _buildPieOrDonutChartVisual({
    required List<String> labels,
    required List<double> values,
    required bool isDonut,
  }) {
    final total = values.fold<double>(0, (sum, v) => sum + math.max(0, v));
    if (total <= 0) {
      return _buildHorizontalBarsChartVisual(
        labels: labels,
        values: values,
        accentColor: _tealBrand,
      );
    }

    final itemCount = math.min(labels.length, math.min(values.length, 8));

    return pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.center,
      children: [
        pw.SizedBox(
          width: 96,
          height: 96,
          child: pw.CustomPaint(
            size: const PdfPoint(96, 96),
            painter: (canvas, size) {
              final cx = size.x / 2;
              final cy = size.y / 2;
              final radius = math.min(cx, cy) - 4;
              var startAngle = math.pi / 2;

              for (var i = 0; i < values.length; i++) {
                final val = math.max(0.0, values[i]);
                if (val <= 0) continue;
                final sweep = (val / total) * 2 * math.pi;
                final color = _seriesPalette[i % _seriesPalette.length];
                const steps = 28;
                canvas
                  ..setFillColor(color)
                  ..moveTo(cx, cy);
                for (var s = 0; s <= steps; s++) {
                  final angle = startAngle - sweep * (s / steps);
                  canvas.lineTo(
                    cx + radius * math.cos(angle),
                    cy + radius * math.sin(angle),
                  );
                }
                canvas
                  ..closePath()
                  ..fillPath();
                startAngle -= sweep;
              }

              if (isDonut) {
                canvas
                  ..setFillColor(PdfColors.white)
                  ..drawEllipse(cx, cy, radius * 0.54, radius * 0.54)
                  ..fillPath();
              }
            },
          ),
        ),
        pw.SizedBox(width: 14),
        pw.Expanded(
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < itemCount; i++) ...[
                pw.Padding(
                  padding: const pw.EdgeInsets.symmetric(vertical: 2),
                  child: pw.Row(
                    children: [
                      pw.Container(
                        width: 8,
                        height: 8,
                        decoration: pw.BoxDecoration(
                          color: _seriesPalette[i % _seriesPalette.length],
                          borderRadius: pw.BorderRadius.circular(2),
                        ),
                      ),
                      pw.SizedBox(width: 6),
                      pw.Expanded(
                        child: pw.Text(
                          labels[i],
                          style: const pw.TextStyle(
                            fontSize: 8.5,
                            color: _slateText,
                          ),
                        ),
                      ),
                      pw.Text(
                        '${_formatDoubleSmart(values[i])} (${(math.max(0, values[i]) / total * 100).toStringAsFixed(1)}%)',
                        style: pw.TextStyle(
                          fontSize: 8,
                          fontWeight: pw.FontWeight.bold,
                          color: _slateDark,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  static pw.Widget _buildBulletChartVisual(BackendChartSpec chart) {
    final actual = chart.values[0];
    final target = chart.values[1];
    final ratio = target > 0 ? (actual / target).clamp(0.0, 1.0) : 0.0;
    final pct = target > 0 ? (actual / target * 100).toStringAsFixed(1) : '0';

    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.stretch,
      children: [
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(
              '${chart.labels[0]}: ${_formatDoubleSmart(actual)}',
              style: pw.TextStyle(
                fontSize: 8.5,
                fontWeight: pw.FontWeight.bold,
                color: _emeraldDark,
              ),
            ),
            pw.Text(
              '${chart.labels[1]}: ${_formatDoubleSmart(target)} ($pct%)',
              style: const pw.TextStyle(fontSize: 8.5, color: _mutedText),
            ),
          ],
        ),
        pw.SizedBox(height: 6),
        pw.LayoutBuilder(
          builder: (context, constraints) {
            final maxWidth = constraints?.maxWidth ?? 420;
            final fillWidth = (maxWidth * ratio).clamp(4.0, maxWidth);
            return pw.Container(
              height: 12,
              decoration: pw.BoxDecoration(
                color: _surfaceLight,
                borderRadius: pw.BorderRadius.circular(6),
                border: pw.Border.all(color: _borderColor, width: 0.6),
              ),
              alignment: pw.Alignment.centerRight,
              child: pw.Container(
                width: fillWidth,
                height: 12,
                decoration: pw.BoxDecoration(
                  color: _tealBrand,
                  borderRadius: pw.BorderRadius.circular(6),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  static pw.Widget _buildSeriesBarsChartVisual(BackendChartSpec chart) {
    final count = math.min(chart.labels.length, 8);
    var globalMax = 0.0;
    for (final s in chart.series) {
      final vals = s['values'] as List;
      for (var i = 0; i < count; i++) {
        globalMax = math.max(globalMax, (vals[i] as num).toDouble().abs());
      }
    }
    if (globalMax <= 0) globalMax = 1.0;

    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.stretch,
      children: [
        // Series Legend
        pw.Wrap(
          spacing: 12,
          runSpacing: 4,
          children: [
            for (var sIdx = 0; sIdx < chart.series.length; sIdx++)
              pw.Row(
                mainAxisSize: pw.MainAxisSize.min,
                children: [
                  pw.Container(
                    width: 8,
                    height: 8,
                    decoration: pw.BoxDecoration(
                      color: _seriesPalette[sIdx % _seriesPalette.length],
                      borderRadius: pw.BorderRadius.circular(2),
                    ),
                  ),
                  pw.SizedBox(width: 4),
                  pw.Text(
                    chart.series[sIdx]['name']?.toString() ?? 'سلسلة ${sIdx + 1}',
                    style: const pw.TextStyle(fontSize: 8, color: _slateText),
                  ),
                ],
              ),
          ],
        ),
        pw.SizedBox(height: 8),
        for (var i = 0; i < count; i++) ...[
          pw.Padding(
            padding: const pw.EdgeInsets.only(bottom: 5),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.stretch,
              children: [
                pw.Text(
                  chart.labels[i],
                  style: pw.TextStyle(
                    fontSize: 8,
                    fontWeight: pw.FontWeight.bold,
                    color: _slateDark,
                  ),
                ),
                pw.SizedBox(height: 2),
                for (var sIdx = 0; sIdx < chart.series.length; sIdx++) ...[
                  () {
                    final val = ((chart.series[sIdx]['values'] as List)[i] as num)
                        .toDouble();
                    final ratio = (val.abs() / globalMax).clamp(0.0, 1.0);
                    return pw.Padding(
                      padding: const pw.EdgeInsets.only(bottom: 2),
                      child: pw.Row(
                        children: [
                          pw.Expanded(
                            child: pw.LayoutBuilder(
                              builder: (ctx, c) {
                                final w = c?.maxWidth ?? 260;
                                return pw.Container(
                                  height: 6,
                                  alignment: pw.Alignment.centerRight,
                                  decoration: pw.BoxDecoration(
                                    color: _surfaceLight,
                                    borderRadius: pw.BorderRadius.circular(3),
                                  ),
                                  child: pw.Container(
                                    width: math.max(3.0, w * ratio),
                                    height: 6,
                                    decoration: pw.BoxDecoration(
                                      color: _seriesPalette[
                                          sIdx % _seriesPalette.length],
                                      borderRadius: pw.BorderRadius.circular(3),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                          pw.SizedBox(width: 6),
                          pw.SizedBox(
                            width: 64,
                            child: pw.Text(
                              _formatDoubleSmart(val),
                              textAlign: pw.TextAlign.left,
                              style: const pw.TextStyle(
                                fontSize: 7.5,
                                color: _slateText,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }(),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }

  static pw.Widget _buildHorizontalBarsChartVisual({
    required List<String> labels,
    required List<double> values,
    required PdfColor accentColor,
    List<String>? displayValues,
  }) {
    final count = math.min(labels.length, math.min(values.length, 10));
    if (count == 0) return pw.SizedBox();
    final maxVal = values
        .take(count)
        .map((v) => v.abs())
        .fold<double>(0.0, math.max);
    final divisor = maxVal <= 0 ? 1.0 : maxVal;

    return pw.Column(
      children: [
        for (var i = 0; i < count; i++)
          pw.Padding(
            padding: const pw.EdgeInsets.symmetric(vertical: 2.5),
            child: pw.Row(
              children: [
                pw.SizedBox(
                  width: 120,
                  child: pw.Text(
                    labels[i],
                    maxLines: 1,
                    style: const pw.TextStyle(fontSize: 8, color: _slateText),
                  ),
                ),
                pw.SizedBox(width: 8),
                pw.Expanded(
                  child: pw.LayoutBuilder(
                    builder: (ctx, c) {
                      final w = c?.maxWidth ?? 220;
                      final ratio = (values[i].abs() / divisor).clamp(0.0, 1.0);
                      return pw.Container(
                        height: 8,
                        alignment: pw.Alignment.centerRight,
                        decoration: pw.BoxDecoration(
                          color: _surfaceLight,
                          borderRadius: pw.BorderRadius.circular(4),
                        ),
                        child: pw.Container(
                          width: math.max(4.0, w * ratio),
                          height: 8,
                          decoration: pw.BoxDecoration(
                            color: values[i] < 0 ? _roseAccent : accentColor,
                            borderRadius: pw.BorderRadius.circular(4),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                pw.SizedBox(width: 8),
                pw.SizedBox(
                  width: 68,
                  child: pw.Text(
                    displayValues != null && i < displayValues.length
                        ? displayValues[i]
                        : _formatDoubleSmart(values[i]),
                    textAlign: pw.TextAlign.left,
                    style: pw.TextStyle(
                      fontSize: 8,
                      fontWeight: pw.FontWeight.bold,
                      color: _slateDark,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  static pw.Widget _buildPreviewChartsSection(DashboardChartData chartData) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.stretch,
      children: [
        pw.Container(
          padding: const pw.EdgeInsets.all(12),
          decoration: pw.BoxDecoration(
            color: PdfColors.white,
            borderRadius: pw.BorderRadius.circular(10),
            border: pw.Border.all(color: _borderColor),
          ),
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.stretch,
            children: [
              pw.Text(
                'الاتجاه الزمني للمبيعات (${chartData.trendPercentage})',
                style: pw.TextStyle(
                  fontSize: 10.5,
                  fontWeight: pw.FontWeight.bold,
                  color: _slateDark,
                ),
              ),
              pw.SizedBox(height: 8),
              _buildLineOrAreaChartVisual(
                labels: chartData.lineXLabels,
                values: chartData.linePoints
                    .map((p) => p * chartData.totalRevenue)
                    .toList(growable: false),
                fillArea: true,
              ),
            ],
          ),
        ),
        pw.SizedBox(height: 10),
        if (chartData.topCategories.isNotEmpty)
          pw.Container(
            padding: const pw.EdgeInsets.all(12),
            decoration: pw.BoxDecoration(
              color: PdfColors.white,
              borderRadius: pw.BorderRadius.circular(10),
              border: pw.Border.all(color: _borderColor),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.stretch,
              children: [
                pw.Text(
                  'مقارنة الفئات الأعلى',
                  style: pw.TextStyle(
                    fontSize: 10.5,
                    fontWeight: pw.FontWeight.bold,
                    color: _slateDark,
                  ),
                ),
                pw.SizedBox(height: 8),
                _buildHorizontalBarsChartVisual(
                  labels: chartData.topCategories
                      .map((e) => e.label)
                      .toList(growable: false),
                  values: chartData.topCategories
                      .map((e) => e.factor * 100)
                      .toList(growable: false),
                  displayValues: chartData.topCategories
                      .map((e) => e.value)
                      .toList(growable: false),
                  accentColor: _tealBrand,
                ),
              ],
            ),
          ),
        if (chartData.donutSegments.isNotEmpty) ...[
          pw.SizedBox(height: 10),
          pw.Container(
            padding: const pw.EdgeInsets.all(12),
            decoration: pw.BoxDecoration(
              color: PdfColors.white,
              borderRadius: pw.BorderRadius.circular(10),
              border: pw.Border.all(color: _borderColor),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.stretch,
              children: [
                pw.Text(
                  'توزيع المساهمة النسبية',
                  style: pw.TextStyle(
                    fontSize: 10.5,
                    fontWeight: pw.FontWeight.bold,
                    color: _slateDark,
                  ),
                ),
                pw.SizedBox(height: 8),
                _buildPieOrDonutChartVisual(
                  labels: chartData.donutSegments
                      .map((e) => e.label)
                      .toList(growable: false),
                  values: chartData.donutSegments
                      .map((e) => e.pct)
                      .toList(growable: false),
                  isDonut: true,
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  static pw.Widget? _buildInventorySection({
    required BackendDashboardData? backendDashboard,
    required BackendAnalysisResult? backendAnalysis,
    required DashboardChartData chartData,
  }) {
    if (backendDashboard != null) {
      final stock = backendAnalysis?.analysis['stock_analysis'];
      final invSection = backendDashboard.section('inventory');
      final Map<String, dynamic> map = stock is Map
          ? Map<String, dynamic>.from(stock)
          : (invSection ?? const <String, dynamic>{});
      if (map.isEmpty) return null;

      final entries = <(String, String)>[];
      void addNum(String key, String label) {
        final v = map[key];
        if (v is num) entries.add((label, _formatNumber(v)));
      }

      addNum('total_products', 'إجمالي الأصناف');
      addNum('healthy_count', 'مخزون آمن');
      addNum('low_stock_count', 'منخفض المخزون');
      addNum('out_of_stock_count', 'نفد من المخزون');
      if (entries.isEmpty) return null;

      return pw.Row(
        children: [
          for (var i = 0; i < entries.length; i++) ...[
            pw.Expanded(
              child: pw.Container(
                padding: const pw.EdgeInsets.all(9),
                decoration: pw.BoxDecoration(
                  color: _surfaceLight,
                  borderRadius: pw.BorderRadius.circular(8),
                  border: pw.Border.all(color: _borderColor),
                ),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      entries[i].$1,
                      style: const pw.TextStyle(fontSize: 8, color: _mutedText),
                    ),
                    pw.SizedBox(height: 3),
                    pw.Text(
                      entries[i].$2,
                      style: pw.TextStyle(
                        fontSize: 11,
                        fontWeight: pw.FontWeight.bold,
                        color: _slateDark,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (i < entries.length - 1) pw.SizedBox(width: 8),
          ],
        ],
      );
    }

    return pw.Container(
      padding: const pw.EdgeInsets.all(10),
      decoration: pw.BoxDecoration(
        color: _surfaceLight,
        borderRadius: pw.BorderRadius.circular(8),
        border: pw.Border.all(color: _borderColor),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceAround,
        children: [
          _buildMetaChip('المنتجات المسجلة', '${chartData.inventoryProductsCount}'),
          _buildMetaChip('أصناف تحتاج مراجعة', '${chartData.inventoryReviewCount}'),
        ],
      ),
    );
  }

  static List<pw.Widget> _buildAlertsAndRecommendationsSection({
    required BackendDashboardData? backendDashboard,
    required DashboardChartData chartData,
  }) {
    final alerts = backendDashboard?.sectionItems('alerts') ?? const [];
    final recs = backendDashboard?.sectionItems('recommendations') ?? const [];

    if (backendDashboard == null) {
      return [
        _buildCalloutBox(
          title: 'تنبيه ذو أولوية',
          body: chartData.aiPriorityAlertText,
          bgColor: _roseSoft,
          borderColor: const PdfColor.fromInt(0xFFFECACA),
          titleColor: _roseAccent,
        ),
        pw.SizedBox(height: 6),
        _buildCalloutBox(
          title: 'توصية تشغيلية',
          body: chartData.aiRecommendationText,
          bgColor: _emeraldSoft,
          borderColor: _emeraldBorder,
          titleColor: _emeraldDark,
        ),
      ];
    }

    final items = <pw.Widget>[];
    for (final alert in alerts.take(6)) {
      final severity = (alert['severity'] ?? '').toString().toLowerCase();
      final isCritical =
          severity == 'critical' || severity == 'urgent' || severity == 'high';
      items.add(
        _buildCalloutBox(
          title: alert['title']?.toString() ?? 'تنبيه تحليلي',
          body: alert['message']?.toString() ?? '',
          bgColor: isCritical ? _roseSoft : _blueSoft,
          borderColor: isCritical
              ? const PdfColor.fromInt(0xFFFECACA)
              : const PdfColor.fromInt(0xFFBFDBFE),
          titleColor: isCritical ? _roseAccent : _blueAccent,
        ),
      );
      items.add(pw.SizedBox(height: 6));
    }

    for (final rec in recs.take(6)) {
      items.add(
        _buildCalloutBox(
          title: rec['title']?.toString() ?? 'توصية ذكية',
          body: rec['message']?.toString() ?? '',
          bgColor: _emeraldSoft,
          borderColor: _emeraldBorder,
          titleColor: _emeraldDark,
        ),
      );
      items.add(pw.SizedBox(height: 6));
    }

    if (items.isEmpty) {
      items.add(
        _buildCalloutBox(
          title: 'ملخص الحالة',
          body: 'لم ترصد فحوصات الملف تنبيهات أو توصيات إضافية تستوجب التدخل.',
          bgColor: _surfaceLight,
          borderColor: _borderColor,
          titleColor: _slateDark,
        ),
      );
    }

    return items;
  }

  static pw.Widget _buildCalloutBox({
    required String title,
    required String body,
    required PdfColor bgColor,
    required PdfColor borderColor,
    required PdfColor titleColor,
  }) {
    return pw.Container(
      width: double.infinity,
      padding: const pw.EdgeInsets.all(9),
      decoration: pw.BoxDecoration(
        color: bgColor,
        borderRadius: pw.BorderRadius.circular(8),
        border: pw.Border.all(color: borderColor, width: 0.7),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            title,
            style: pw.TextStyle(
              fontSize: 9,
              fontWeight: pw.FontWeight.bold,
              color: titleColor,
            ),
          ),
          if (body.trim().isNotEmpty) ...[
            pw.SizedBox(height: 2),
            pw.Text(
              body,
              style: const pw.TextStyle(fontSize: 8.5, color: _slateText),
            ),
          ],
        ],
      ),
    );
  }

  static pw.Widget _buildDataQualitySection({
    required BackendDashboardData? backendDashboard,
    required DashboardChartData chartData,
  }) {
    final quality = backendDashboard?.section('data_quality');
    final dataset = backendDashboard?.dataset ?? const <String, dynamic>{};
    final rows = dataset['rows'] is num
        ? _formatNumber(dataset['rows'] as num)
        : _formatNumber(chartData.totalRows);
    final cols = dataset['columns_count'] is num
        ? _formatNumber(dataset['columns_count'] as num)
        : _formatNumber(chartData.totalColumns);
    final missing = quality?['missing_cells'] is num
        ? _formatNumber(quality!['missing_cells'] as num)
        : '—';
    final duplicates =
        (quality?['duplicate_rows'] ?? dataset['duplicate_rows']) is num
            ? _formatNumber(
                (quality?['duplicate_rows'] ?? dataset['duplicate_rows']) as num,
              )
            : '—';
    final summary = quality?['message']?.toString().trim();

    return pw.Container(
      padding: const pw.EdgeInsets.all(10),
      decoration: pw.BoxDecoration(
        color: PdfColors.white,
        borderRadius: pw.BorderRadius.circular(8),
        border: pw.Border.all(color: _borderColor),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.stretch,
        children: [
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              _buildMetaChip('إجمالي الصفوف', rows),
              _buildMetaChip('عدد الأعمدة', cols),
              _buildMetaChip('القيم المفقودة', missing),
              _buildMetaChip('الصفوف المكررة', duplicates),
            ],
          ),
          if (summary != null && summary.isNotEmpty) ...[
            pw.SizedBox(height: 8),
            pw.Container(
              padding: const pw.EdgeInsets.symmetric(
                horizontal: 8,
                vertical: 6,
              ),
              decoration: pw.BoxDecoration(
                color: _emeraldSoft,
                borderRadius: pw.BorderRadius.circular(6),
                border: pw.Border.all(color: _emeraldBorder, width: 0.6),
              ),
              child: pw.Text(
                summary,
                style: const pw.TextStyle(fontSize: 8.5, color: _emeraldDark),
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ===========================================================================
  // SMART ANALYST CONVERSATION CARDS
  // ===========================================================================

  static pw.Widget _buildAnalystSessionMetaCard({
    required String sessionTitle,
    required int messageCount,
    required AnalystDataSourceContext? contextData,
  }) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(10),
      decoration: pw.BoxDecoration(
        color: _surfaceLight,
        borderRadius: pw.BorderRadius.circular(8),
        border: pw.Border.all(color: _borderColor),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              _buildMetaChip('عنوان الجلسة', sessionTitle),
              _buildMetaChip('عدد الرسائل', '$messageCount'),
              _buildMetaChip(
                'حالة التحليل',
                contextData?.status ?? 'متاح للمحادثة',
              ),
              if (contextData?.inspectedRows != null)
                _buildMetaChip(
                  'الصفوف المفحوصة',
                  _formatNumber(contextData!.inspectedRows!),
                ),
            ],
          ),
          if (contextData != null && contextData.availableTopics.isNotEmpty) ...[
            pw.SizedBox(height: 8),
            pw.Text(
              'المحاور المتاحة في الملف: ${contextData.availableTopics.join('  •  ')}',
              style: const pw.TextStyle(fontSize: 8, color: _slateText),
            ),
          ],
        ],
      ),
    );
  }

  static pw.Widget _buildAnalystMessageCard(
    AnalystChatMessage message,
    int totalMessages,
  ) {
    if (message.sender == AnalystMessageSender.user) {
      return pw.Container(
        padding: const pw.EdgeInsets.all(10),
        decoration: pw.BoxDecoration(
          color: _emeraldSoft,
          borderRadius: pw.BorderRadius.circular(8),
          border: pw.Border.all(color: _emeraldBorder, width: 0.8),
        ),
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text(
                  'سؤال المستخدم',
                  style: pw.TextStyle(
                    fontSize: 8.5,
                    fontWeight: pw.FontWeight.bold,
                    color: _emeraldDark,
                  ),
                ),
                pw.Text(
                  message.timestamp,
                  style: const pw.TextStyle(fontSize: 7.5, color: _mutedText),
                ),
              ],
            ),
            pw.SizedBox(height: 4),
            pw.Text(
              message.text,
              style: pw.TextStyle(
                fontSize: 9.5,
                fontWeight: pw.FontWeight.bold,
                color: _slateDark,
              ),
            ),
          ],
        ),
      );
    }

    final status = message.answerStatus;
    final statusText = status == 'supported'
        ? 'مدعوم ببيانات الملف'
        : status == 'insufficient'
            ? 'بيانات غير كافية'
            : status == 'error'
                ? 'تعذر التحليل'
                : 'StockMind AI';
    final statusColor = status == 'error'
        ? _roseAccent
        : status == 'insufficient'
            ? _amberAccent
            : _tealBrand;
    final statusBg = status == 'error'
        ? _roseSoft
        : status == 'insufficient'
            ? _amberSoft
            : _emeraldSoft;

    return pw.Container(
      padding: const pw.EdgeInsets.all(11),
      decoration: pw.BoxDecoration(
        color: PdfColors.white,
        borderRadius: pw.BorderRadius.circular(8),
        border: pw.Border.all(color: _borderColor),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Row(
                children: [
                  pw.Text(
                    message.senderName,
                    style: pw.TextStyle(
                      fontSize: 9,
                      fontWeight: pw.FontWeight.bold,
                      color: _slateDark,
                    ),
                  ),
                  pw.SizedBox(width: 8),
                  pw.Container(
                    padding: const pw.EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: pw.BoxDecoration(
                      color: statusBg,
                      borderRadius: pw.BorderRadius.circular(4),
                    ),
                    child: pw.Text(
                      statusText,
                      style: pw.TextStyle(
                        fontSize: 7.5,
                        fontWeight: pw.FontWeight.bold,
                        color: statusColor,
                      ),
                    ),
                  ),
                ],
              ),
              pw.Text(
                message.timestamp,
                style: const pw.TextStyle(fontSize: 7.5, color: _mutedText),
              ),
            ],
          ),
          if (message.answerTitle != null &&
              message.answerTitle!.trim().isNotEmpty) ...[
            pw.SizedBox(height: 6),
            pw.Text(
              message.answerTitle!,
              style: pw.TextStyle(
                fontSize: 10.5,
                fontWeight: pw.FontWeight.bold,
                color: _slateDark,
              ),
            ),
          ],
          pw.SizedBox(height: 5),
          pw.Text(
            message.text,
            style: const pw.TextStyle(
              fontSize: 9,
              color: _slateText,
              lineSpacing: 2.2,
            ),
          ),

          // Evidence Items
          if (message.evidenceItems.isNotEmpty) ...[
            pw.SizedBox(height: 8),
            pw.Text(
              'الأدلة الرقمية المستند إليها:',
              style: pw.TextStyle(
                fontSize: 8.5,
                fontWeight: pw.FontWeight.bold,
                color: _slateDark,
              ),
            ),
            pw.SizedBox(height: 4),
            _buildRtlStyledTable(
              headers: const ['البند', 'القيمة', 'المصدر / التفاصيل'],
              rows: [
                for (final ev in message.evidenceItems)
                  [
                    ev.label,
                    ev.unit.isEmpty ? ev.value : '${ev.value} ${ev.unit}',
                    [ev.source, ev.detail]
                        .where((s) => s.trim().isNotEmpty)
                        .join(' • '),
                  ],
              ],
              columnFlexes: const [2.2, 1.4, 2.4],
              rightAlignedColumns: const {0, 2},
            ),
          ],

          // Trust / Transparency Note
          if ((message.transparencyNote ?? message.trustNotice ?? '')
              .trim()
              .isNotEmpty) ...[
            pw.SizedBox(height: 8),
            _buildCalloutBox(
              title: 'ملاحظة الشفافية الإحصائية',
              body: (message.transparencyNote ?? message.trustNotice)!,
              bgColor: _blueSoft,
              borderColor: const PdfColor.fromInt(0xFFBFDBFE),
              titleColor: _blueAccent,
            ),
          ],

          // Recommended Action
          if (message.recommendedAction != null &&
              message.recommendedAction!.trim().isNotEmpty) ...[
            pw.SizedBox(height: 6),
            _buildCalloutBox(
              title: 'الإجراء المقترح',
              body: message.recommendedAction!,
              bgColor: _emeraldSoft,
              borderColor: _emeraldBorder,
              titleColor: _emeraldDark,
            ),
          ],

          // Suggested questions (only shown if only the welcome message exists)
          if (totalMessages == 1 &&
              message.suggestedQuestions != null &&
              message.suggestedQuestions!.isNotEmpty) ...[
            pw.SizedBox(height: 8),
            pw.Text(
              'الأسئلة الاسترشادية المقترحة:',
              style: pw.TextStyle(
                fontSize: 8.5,
                fontWeight: pw.FontWeight.bold,
                color: _mutedText,
              ),
            ),
            pw.SizedBox(height: 4),
            for (final q in message.suggestedQuestions!)
              pw.Padding(
                padding: const pw.EdgeInsets.only(bottom: 2),
                child: pw.Text(
                  '• ${q.text}',
                  style: const pw.TextStyle(fontSize: 8.5, color: _slateText),
                ),
              ),
          ],
        ],
      ),
    );
  }
}
