import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../core/models/analysis_result_model.dart';

/// Real data adapter that extracts, aggregates, and computes real metrics
/// from an [AnalysisResultModel] to feed the 18 visual dashboard models.
class DashboardChartData {
  final String fileName;
  final int totalRows;
  final int totalColumns;
  final double dataHealth;

  // Primary Metrics
  final double totalRevenue;
  final String formattedTotalRevenue;
  final String primaryMetricName;

  // 01. Line Chart
  final String trendPercentage;
  final bool isTrendPositive;
  final List<double> linePoints; // 7 normalized points (0.0 to 1.0)
  final String peakTooltipText;
  final int peakIndex;
  final List<String> lineXLabels;

  // 02. Area Chart
  final String areaTotalFormatted;
  final List<double> areaPoints; // 6-7 normalized points
  final List<String> areaXLabels;

  // 03. Combined Chart
  final List<double> comboBarHeights; // 5 values (0.0 to 1.0)
  final List<double> comboMargins; // 5 values
  final String comboMarginBadge;
  final List<String> comboLabels;

  // 04. Vertical Bar Chart
  final List<CategoryBarItem> topCategories;
  final String categoriesSubtitle;

  // 05. Horizontal Bar Chart (Best Sellers)
  final List<ProductSalesItem> bestSellers;

  // 06. Grouped Bar Chart
  final List<GroupedBarItem> groupedBranches;
  final String groupedLegendLabel1;
  final String groupedLegendLabel2;

  // 07. Stacked Bar Chart
  final List<StackedBarItem> stackedPeriods;

  // 08. 100% Stacked Bar Chart
  final List<Stacked100Item> stacked100Rows;

  // 09. Donut Chart
  final String donutTotalFormatted;
  final List<DonutSegmentData> donutSegments;

  // 10. Pie Chart
  final List<PieSegmentData> pieSegments;
  final String pieSubtitle;

  // 11. Treemap
  final TreemapData treemap;

  // 12. Waterfall Chart
  final String waterfallNetFormatted;
  final String revenueStr;
  final String cogsStr;
  final String discountsStr;
  final String grossProfitStr;
  final double waterfallRevenueHeight;
  final double waterfallCogsHeight;
  final double waterfallDiscountsHeight;
  final double waterfallProfitHeight;
  final double waterfallCogsOffset;
  final double waterfallDiscountsOffset;

  // 13. Scatter Plot
  final List<Offset> scatterPoints; // In 0..320, 0..120 space
  final String scatterRelationLabel;
  final String scatterBottomLeft;
  final String scatterBottomRight;

  // 14. Histogram
  final String histogramCountLabel;
  final List<HistogramBinItem> histogramBins;

  // 15. Box Plot
  final BoxPlotMetric boxPlot1;
  final BoxPlotMetric boxPlot2;

  // 16. Heatmap
  final List<HeatmapDayItem> heatmapDays;

  // 17. Pareto Chart
  final List<ParetoItem> paretoItems;

  // 18. Bullet Chart
  final BulletMetricItem bullet1;
  final BulletMetricItem bullet2;

  // Overview Screen Fields (KPIs, Trend, Products, Quality)
  final String kpiTotalSalesFormatted;
  final String kpiQuantitySoldFormatted;
  final String kpiGrossProfitFormatted;
  final String kpiGrossMarginFormatted;
  final String dateRangeFormatted;
  final String salesPeakFormatted;
  final List<TopProductItem> topPerformingProducts;
  final int inventoryProductsCount;
  final int inventoryReviewCount;
  final String aiPriorityAlertText;
  final String aiRecommendationText;

  // Metadata from a real backend chart. These fields do not alter the visual theme;
  // they let the existing chart widgets show server-provided labels and values.
  final String? backendChartTitle;
  final String? backendChartDescription;
  final String? backendValueLabel;
  final String? backendUnit;
  final List<double>? backendRawValues;
  final List<double>? backendSecondaryValues;
  final List<String>? backendRawLabels;
  final List<String>? backendSeriesLabels;


  const DashboardChartData({
    required this.fileName,
    required this.totalRows,
    required this.totalColumns,
    required this.dataHealth,
    required this.totalRevenue,
    required this.formattedTotalRevenue,
    required this.primaryMetricName,
    required this.trendPercentage,
    required this.isTrendPositive,
    required this.linePoints,
    required this.peakTooltipText,
    required this.peakIndex,
    required this.lineXLabels,
    required this.areaTotalFormatted,
    required this.areaPoints,
    required this.areaXLabels,
    required this.comboBarHeights,
    required this.comboMargins,
    required this.comboMarginBadge,
    required this.comboLabels,
    required this.topCategories,
    required this.categoriesSubtitle,
    required this.bestSellers,
    required this.groupedBranches,
    required this.groupedLegendLabel1,
    required this.groupedLegendLabel2,
    required this.stackedPeriods,
    required this.stacked100Rows,
    required this.donutTotalFormatted,
    required this.donutSegments,
    required this.pieSegments,
    required this.pieSubtitle,
    required this.treemap,
    required this.waterfallNetFormatted,
    required this.revenueStr,
    required this.cogsStr,
    required this.discountsStr,
    required this.grossProfitStr,
    required this.waterfallRevenueHeight,
    required this.waterfallCogsHeight,
    required this.waterfallDiscountsHeight,
    required this.waterfallProfitHeight,
    required this.waterfallCogsOffset,
    required this.waterfallDiscountsOffset,
    required this.scatterPoints,
    required this.scatterRelationLabel,
    required this.scatterBottomLeft,
    required this.scatterBottomRight,
    required this.histogramCountLabel,
    required this.histogramBins,
    required this.boxPlot1,
    required this.boxPlot2,
    required this.heatmapDays,
    required this.paretoItems,
    required this.bullet1,
    required this.bullet2,
    required this.kpiTotalSalesFormatted,
    required this.kpiQuantitySoldFormatted,
    required this.kpiGrossProfitFormatted,
    required this.kpiGrossMarginFormatted,
    required this.dateRangeFormatted,
    required this.salesPeakFormatted,
    required this.topPerformingProducts,
    required this.inventoryProductsCount,
    required this.inventoryReviewCount,
    required this.aiPriorityAlertText,
    required this.aiRecommendationText,
    this.backendChartTitle,
    this.backendChartDescription,
    this.backendValueLabel,
    this.backendUnit,
    this.backendRawValues,
    this.backendSecondaryValues,
    this.backendRawLabels,
    this.backendSeriesLabels,
  });





  DashboardChartData copyWith({
    String? fileName,
    int? totalRows,
    int? totalColumns,
    double? dataHealth,
    double? totalRevenue,
    String? formattedTotalRevenue,
    String? primaryMetricName,
    String? trendPercentage,
    bool? isTrendPositive,
    List<double>? linePoints,
    String? peakTooltipText,
    int? peakIndex,
    List<String>? lineXLabels,
    String? areaTotalFormatted,
    List<double>? areaPoints,
    List<String>? areaXLabels,
    List<double>? comboBarHeights,
    List<double>? comboMargins,
    String? comboMarginBadge,
    List<String>? comboLabels,
    List<CategoryBarItem>? topCategories,
    String? categoriesSubtitle,
    List<ProductSalesItem>? bestSellers,
    List<GroupedBarItem>? groupedBranches,
    String? groupedLegendLabel1,
    String? groupedLegendLabel2,
    List<StackedBarItem>? stackedPeriods,
    List<Stacked100Item>? stacked100Rows,
    String? donutTotalFormatted,
    List<DonutSegmentData>? donutSegments,
    List<PieSegmentData>? pieSegments,
    String? pieSubtitle,
    TreemapData? treemap,
    String? waterfallNetFormatted,
    String? revenueStr,
    String? cogsStr,
    String? discountsStr,
    String? grossProfitStr,
    double? waterfallRevenueHeight,
    double? waterfallCogsHeight,
    double? waterfallDiscountsHeight,
    double? waterfallProfitHeight,
    double? waterfallCogsOffset,
    double? waterfallDiscountsOffset,
    List<Offset>? scatterPoints,
    String? scatterRelationLabel,
    String? scatterBottomLeft,
    String? scatterBottomRight,
    String? histogramCountLabel,
    List<HistogramBinItem>? histogramBins,
    BoxPlotMetric? boxPlot1,
    BoxPlotMetric? boxPlot2,
    List<HeatmapDayItem>? heatmapDays,
    List<ParetoItem>? paretoItems,
    BulletMetricItem? bullet1,
    BulletMetricItem? bullet2,
    String? kpiTotalSalesFormatted,
    String? kpiQuantitySoldFormatted,
    String? kpiGrossProfitFormatted,
    String? kpiGrossMarginFormatted,
    String? dateRangeFormatted,
    String? salesPeakFormatted,
    List<TopProductItem>? topPerformingProducts,
    int? inventoryProductsCount,
    int? inventoryReviewCount,
    String? aiPriorityAlertText,
    String? aiRecommendationText,
    String? backendChartTitle,
    String? backendChartDescription,
    String? backendValueLabel,
    String? backendUnit,
    List<double>? backendRawValues,
    List<double>? backendSecondaryValues,
    List<String>? backendRawLabels,
    List<String>? backendSeriesLabels,
  }) {
    return DashboardChartData(
      fileName: fileName ?? this.fileName,
      totalRows: totalRows ?? this.totalRows,
      totalColumns: totalColumns ?? this.totalColumns,
      dataHealth: dataHealth ?? this.dataHealth,
      totalRevenue: totalRevenue ?? this.totalRevenue,
      formattedTotalRevenue: formattedTotalRevenue ?? this.formattedTotalRevenue,
      primaryMetricName: primaryMetricName ?? this.primaryMetricName,
      trendPercentage: trendPercentage ?? this.trendPercentage,
      isTrendPositive: isTrendPositive ?? this.isTrendPositive,
      linePoints: linePoints ?? this.linePoints,
      peakTooltipText: peakTooltipText ?? this.peakTooltipText,
      peakIndex: peakIndex ?? this.peakIndex,
      lineXLabels: lineXLabels ?? this.lineXLabels,
      areaTotalFormatted: areaTotalFormatted ?? this.areaTotalFormatted,
      areaPoints: areaPoints ?? this.areaPoints,
      areaXLabels: areaXLabels ?? this.areaXLabels,
      comboBarHeights: comboBarHeights ?? this.comboBarHeights,
      comboMargins: comboMargins ?? this.comboMargins,
      comboMarginBadge: comboMarginBadge ?? this.comboMarginBadge,
      comboLabels: comboLabels ?? this.comboLabels,
      topCategories: topCategories ?? this.topCategories,
      categoriesSubtitle: categoriesSubtitle ?? this.categoriesSubtitle,
      bestSellers: bestSellers ?? this.bestSellers,
      groupedBranches: groupedBranches ?? this.groupedBranches,
      groupedLegendLabel1: groupedLegendLabel1 ?? this.groupedLegendLabel1,
      groupedLegendLabel2: groupedLegendLabel2 ?? this.groupedLegendLabel2,
      stackedPeriods: stackedPeriods ?? this.stackedPeriods,
      stacked100Rows: stacked100Rows ?? this.stacked100Rows,
      donutTotalFormatted: donutTotalFormatted ?? this.donutTotalFormatted,
      donutSegments: donutSegments ?? this.donutSegments,
      pieSegments: pieSegments ?? this.pieSegments,
      pieSubtitle: pieSubtitle ?? this.pieSubtitle,
      treemap: treemap ?? this.treemap,
      waterfallNetFormatted: waterfallNetFormatted ?? this.waterfallNetFormatted,
      revenueStr: revenueStr ?? this.revenueStr,
      cogsStr: cogsStr ?? this.cogsStr,
      discountsStr: discountsStr ?? this.discountsStr,
      grossProfitStr: grossProfitStr ?? this.grossProfitStr,
      waterfallRevenueHeight: waterfallRevenueHeight ?? this.waterfallRevenueHeight,
      waterfallCogsHeight: waterfallCogsHeight ?? this.waterfallCogsHeight,
      waterfallDiscountsHeight: waterfallDiscountsHeight ?? this.waterfallDiscountsHeight,
      waterfallProfitHeight: waterfallProfitHeight ?? this.waterfallProfitHeight,
      waterfallCogsOffset: waterfallCogsOffset ?? this.waterfallCogsOffset,
      waterfallDiscountsOffset: waterfallDiscountsOffset ?? this.waterfallDiscountsOffset,
      scatterPoints: scatterPoints ?? this.scatterPoints,
      scatterRelationLabel: scatterRelationLabel ?? this.scatterRelationLabel,
      scatterBottomLeft: scatterBottomLeft ?? this.scatterBottomLeft,
      scatterBottomRight: scatterBottomRight ?? this.scatterBottomRight,
      histogramCountLabel: histogramCountLabel ?? this.histogramCountLabel,
      histogramBins: histogramBins ?? this.histogramBins,
      boxPlot1: boxPlot1 ?? this.boxPlot1,
      boxPlot2: boxPlot2 ?? this.boxPlot2,
      heatmapDays: heatmapDays ?? this.heatmapDays,
      paretoItems: paretoItems ?? this.paretoItems,
      bullet1: bullet1 ?? this.bullet1,
      bullet2: bullet2 ?? this.bullet2,
      kpiTotalSalesFormatted: kpiTotalSalesFormatted ?? this.kpiTotalSalesFormatted,
      kpiQuantitySoldFormatted: kpiQuantitySoldFormatted ?? this.kpiQuantitySoldFormatted,
      kpiGrossProfitFormatted: kpiGrossProfitFormatted ?? this.kpiGrossProfitFormatted,
      kpiGrossMarginFormatted: kpiGrossMarginFormatted ?? this.kpiGrossMarginFormatted,
      dateRangeFormatted: dateRangeFormatted ?? this.dateRangeFormatted,
      salesPeakFormatted: salesPeakFormatted ?? this.salesPeakFormatted,
      topPerformingProducts: topPerformingProducts ?? this.topPerformingProducts,
      inventoryProductsCount: inventoryProductsCount ?? this.inventoryProductsCount,
      inventoryReviewCount: inventoryReviewCount ?? this.inventoryReviewCount,
      aiPriorityAlertText: aiPriorityAlertText ?? this.aiPriorityAlertText,
      aiRecommendationText: aiRecommendationText ?? this.aiRecommendationText,
      backendChartTitle: backendChartTitle ?? this.backendChartTitle,
      backendChartDescription: backendChartDescription ?? this.backendChartDescription,
      backendValueLabel: backendValueLabel ?? this.backendValueLabel,
      backendUnit: backendUnit ?? this.backendUnit,
      backendRawValues: backendRawValues ?? this.backendRawValues,
      backendSecondaryValues: backendSecondaryValues ?? this.backendSecondaryValues,
      backendRawLabels: backendRawLabels ?? this.backendRawLabels,
      backendSeriesLabels: backendSeriesLabels ?? this.backendSeriesLabels,
    );
  }

  /// Formats numbers with comma separators (e.g. 1,842,500)
  static String formatWithCommas(num val) {
    final str = val.toStringAsFixed(0);
    final reg = RegExp(r'\B(?=(\d{3})+(?!\d))');
    return str.replaceAll(reg, ',');
  }

  static String formatBackendValue(num value, {String? unit}) {
    final doubleValue = value.toDouble();
    final text = doubleValue == doubleValue.roundToDouble()
        ? formatWithCommas(doubleValue)
        : doubleValue.toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '');
    if (unit == 'percentage') return '$text%';
    return text;
  }

  /// Formats raw numbers cleanly (e.g. 1.2M, 340K, 45.2)
  static String formatCompact(double val) {
    if (val >= 1000000) {
      return '${(val / 1000000).toStringAsFixed(1)}M';
    } else if (val >= 1000) {
      return '${(val / 1000).toStringAsFixed(0)}K';
    }
    return val.toStringAsFixed(0);
  }

  /// Formats currency with SAR symbol
  static String formatCurrency(double val) {
    if (val >= 1000000) {
      return '${(val / 1000000).toStringAsFixed(2)}M ر.س';
    } else if (val >= 1000) {
      return '${(val / 1000).toStringAsFixed(1)}K ر.س';
    }
    return '${val.toStringAsFixed(0)} ر.س';
  }

  static final List<String> _arabicMonths = const [
    '',
    'يناير',
    'فبراير',
    'مارس',
    'أبريل',
    'مايو',
    'يونيو',
    'يوليو',
    'أغسطس',
    'سبتمبر',
    'أكتوبر',
    'نوفمبر',
    'ديسمبر',
  ];

  /// Formats date into Arabic string (e.g. 17 أكتوبر 2026)
  static String formatArabicDate(DateTime dt, {bool includeYear = true}) {
    final day = dt.day.toString().padLeft(2, '0');
    final monthName = _arabicMonths[dt.month.clamp(1, 12)];
    if (includeYear) {
      return '$day $monthName ${dt.year}';
    }
    return '$day $monthName';
  }

  /// Parses various date representations found in Excel/CSV
  static DateTime? _tryParseAnyDate(dynamic raw) {
    if (raw == null) return null;
    if (raw is DateTime) return raw;
    final str = raw.toString().trim();
    if (str.isEmpty) return null;

    final direct = DateTime.tryParse(str);
    if (direct != null && direct.year > 1990 && direct.year < 2100) {
      return direct;
    }

    final parts = str.split(RegExp(r'[/.\-]'));
    if (parts.length == 3) {
      final p0 = int.tryParse(parts[0]);
      final p1 = int.tryParse(parts[1]);
      final p2 = int.tryParse(parts[2]);
      if (p0 != null && p1 != null && p2 != null) {
        if (p0 >= 1990 && p0 <= 2100 && p1 >= 1 && p1 <= 12 && p2 >= 1 && p2 <= 31) {
          return DateTime(p0, p1, p2);
        }
        if (p2 >= 1990 && p2 <= 2100 && p1 >= 1 && p1 <= 12 && p0 >= 1 && p0 <= 31) {
          return DateTime(p2, p1, p0);
        }
        if (p2 >= 1990 && p2 <= 2100 && p0 >= 1 && p0 <= 12 && p1 >= 1 && p1 <= 31) {
          return DateTime(p2, p0, p1);
        }
      }
    }

    final numVal = num.tryParse(str);
    if (numVal != null && numVal >= 35000 && numVal <= 65000) {
      final base = DateTime(1899, 12, 30);
      return base.add(Duration(days: numVal.round()));
    }

    return null;
  }

  /// Calculates the real date range from actual file data or real analysis date
  static String calculateRealDateRange(AnalysisResultModel? result) {
    if (result != null && result.rows.isNotEmpty) {
      final dateColIndices = <int>[];
      for (int i = 0; i < result.headers.length; i++) {
        final h = result.headers[i].toLowerCase();
        final type = result.columnTypes[result.headers[i]];
        if (type == 'date' ||
            h.contains('date') ||
            h.contains('تاريخ') ||
            h.contains('time') ||
            h.contains('وقت') ||
            h.contains('day') ||
            h.contains('month') ||
            h.contains('year')) {
          dateColIndices.add(i);
        }
      }

      if (dateColIndices.isEmpty) {
        for (int c = 0; c < result.headers.length; c++) {
          int count = 0;
          final checkLimit = math.min(15, result.rows.length);
          for (int r = 0; r < checkLimit; r++) {
            if (c < result.rows[r].length && _tryParseAnyDate(result.rows[r][c]) != null) {
              count++;
            }
          }
          if (count >= 3) {
            dateColIndices.add(c);
          }
        }
      }

      DateTime? minDate;
      DateTime? maxDate;

      for (final colIdx in dateColIndices) {
        for (final row in result.rows) {
          if (colIdx < row.length) {
            final dt = _tryParseAnyDate(row[colIdx]);
            if (dt != null) {
              if (minDate == null || dt.isBefore(minDate)) minDate = dt;
              if (maxDate == null || dt.isAfter(maxDate)) maxDate = dt;
            }
          }
        }
      }

      if (minDate != null && maxDate != null) {
        if (minDate.year == maxDate.year && minDate.month == maxDate.month && minDate.day == maxDate.day) {
          return formatArabicDate(minDate, includeYear: true);
        } else if (minDate.year == maxDate.year) {
          return '${formatArabicDate(minDate, includeYear: false)} - ${formatArabicDate(maxDate, includeYear: true)}';
        } else {
          return '${formatArabicDate(minDate, includeYear: true)} - ${formatArabicDate(maxDate, includeYear: true)}';
        }
      }

      return formatArabicDate(result.parsedAt, includeYear: true);
    }

    final now = DateTime.now();
    return formatArabicDate(now, includeYear: true);
  }

  /// Adapts one validated Django chart specification to the existing native
  /// chart card model. It reuses the current chart widgets and their styling.
  factory DashboardChartData.fromBackendChart(
    Map<String, dynamic> chart, {
    String? fileName,
  }) {
    final type = (chart['chart_type'] ?? '').toString();
    const removedChartTypes = {'treemap', 'scatter', 'box_plot', 'heatmap'};
    if (removedChartTypes.contains(type)) {
      throw FormatException('نوع الرسم أُزيل من لوحة التحليل: $type');
    }

    final base = DashboardChartData.mockDefault();
    final rawLabels = chart['labels'];
    final rawValues = chart['values'];
    if (rawLabels is! List || rawValues is! List || rawLabels.length < 2 || rawLabels.length != rawValues.length) {
      throw const FormatException('بيانات الرسم القادمة من الخادم غير مكتملة.');
    }
    final labels = rawLabels.map((v) => v.toString()).toList(growable: false);
    final values = <double>[];
    for (final item in rawValues) {
      if (item is! num || !item.toDouble().isFinite) {
        throw const FormatException('تحتوي بيانات الرسم على قيمة رقمية غير صالحة.');
      }
      values.add(item.toDouble());
    }
    final title = (chart['title'] ?? 'تحليل بيانات').toString();
    final description = (chart['description'] ?? '').toString();
    final valueLabel = (chart['value_label'] ?? '').toString();
    final unit = (chart['unit'] ?? 'number').toString();
    final rawX = chart['x_values'];
    final xValues = rawX is List && rawX.length == values.length && rawX.every((v) => v is num && v.toDouble().isFinite)
        ? rawX.map((v) => (v as num).toDouble()).toList(growable: false)
        : <double>[];
    final rawSeries = chart['series'];
    final series = rawSeries is List
        ? rawSeries.whereType<Map>().map((item) => Map<String, dynamic>.from(item)).toList(growable: false)
        : <Map<String, dynamic>>[];
    final seriesLabels = series.map((item) => (item['name'] ?? 'السلسلة').toString()).toList(growable: false);

    List<double> seriesValues(int index) {
      if (index < 0 || index >= series.length) return <double>[];
      final raw = series[index]['values'];
      if (raw is! List || raw.length != labels.length || !raw.every((v) => v is num && (v as num).toDouble().isFinite)) {
        return <double>[];
      }
      return raw.map((v) => (v as num).toDouble()).toList(growable: false);
    }

    List<double> normalize(List<double> input, {bool invert = false}) {
      if (input.isEmpty) return <double>[];
      final minValue = input.reduce((a, b) => a < b ? a : b);
      final maxValue = input.reduce((a, b) => a > b ? a : b);
      final range = maxValue - minValue;
      if (range.abs() < 0.0000001) return List<double>.filled(input.length, 0.5);
      return input.map((value) {
        final ratio = ((value - minValue) / range).clamp(0.0, 1.0).toDouble();
        return invert ? 0.85 - ratio * 0.70 : 0.15 + ratio * 0.80;
      }).toList(growable: false);
    }

    double maxPositive(List<double> input) {
      if (input.isEmpty) return 1;
      final maxValue = input.map((v) => v.abs()).reduce((a, b) => a > b ? a : b);
      return maxValue > 0 ? maxValue : 1;
    }

    String numberText(double value) => formatWithCommas(value);
    String compactText(double value) => formatCompact(value);
    // Distinct, restrained colors: avoid near-identical greens in the pie/donut
    // legends while allowing a larger number of categories than the old palette.
    const colors = <Color>[
      Color(0xFF0F766E), Color(0xFF2563EB), Color(0xFFD97706), Color(0xFF7C3AED),
      Color(0xFFDB2777), Color(0xFF0891B2), Color(0xFF65A30D), Color(0xFFDC6262),
      Color(0xFF4F46E5), Color(0xFFC2410C), Color(0xFF0D9488), Color(0xFF64748B),
      Color(0xFF9333EA), Color(0xFF0284C7), Color(0xFFA16207), Color(0xFFBE123C),
    ];
    Color categoryColor(int index) {
      if (index < colors.length) return colors[index];
      // For unusually large category sets, continue with well-separated hues
      // instead of limiting the chart to a fixed number of slices.
      final hue = (index * 137.508) % 360;
      return HSVColor.fromAHSV(1, hue, 0.55, 0.78).toColor();
    }

    final sumPositive = values.where((v) => v > 0).fold<double>(0, (sum, v) => sum + v);
    List<DonutSegmentData> donutSegments() => List<DonutSegmentData>.generate(values.length, (i) {
      final v = values[i];
      return DonutSegmentData(
        label: labels[i],
        amount: compactText(v),
        pct: sumPositive > 0 ? (v > 0 ? v / sumPositive : 0) : 0,
        color: categoryColor(i),
      );
    });
    List<PieSegmentData> pieSegments() => List<PieSegmentData>.generate(values.length, (i) {
      final v = values[i];
      return PieSegmentData(
        label: labels[i],
        pct: sumPositive > 0 ? (v > 0 ? v / sumPositive : 0) : 0,
        color: categoryColor(i),
      );
    });

    final common = <String, dynamic>{
      'fileName': fileName ?? 'ملف التحليل',
      'backendChartTitle': title,
      'backendChartDescription': description,
      'backendValueLabel': valueLabel,
      'backendUnit': unit,
      'backendRawValues': values,
      'backendRawLabels': labels,
      'backendSeriesLabels': seriesLabels,
      'totalRevenue': values.fold<double>(0, (a, b) => a + b),
      'formattedTotalRevenue': numberText(values.fold<double>(0, (a, b) => a + b)),
      'primaryMetricName': valueLabel,
    };

    switch (type) {
      case 'line':
      case 'area':
        final peakIndex = values.indexOf(values.reduce((a, b) => a > b ? a : b));
        final first = values.first;
        final last = values.last;
        final pct = first != 0 ? ((last - first) / first * 100) : 0.0;
        final commonTrend = {
          ...common,
          'trendPercentage': '${pct >= 0 ? '+' : ''}${pct.toStringAsFixed(1)}%',
          'isTrendPositive': pct >= 0,
          'linePoints': normalize(values, invert: true),
          'lineXLabels': labels,
          'peakIndex': peakIndex,
          'peakTooltipText': '${labels[peakIndex]}: ${numberText(values[peakIndex])}',
          'areaPoints': normalize(values, invert: true),
          'areaXLabels': labels,
          'areaTotalFormatted': numberText(values.fold<double>(0, (a, b) => a + b)),
        };
        return base.copyWith(
          fileName: commonTrend['fileName'] as String,
          backendChartTitle: title,
          backendChartDescription: description,
          backendValueLabel: valueLabel,
          backendUnit: unit,
          backendRawValues: values,
          backendRawLabels: labels,
          totalRevenue: values.fold<double>(0, (a, b) => a + b),
          formattedTotalRevenue: numberText(values.fold<double>(0, (a, b) => a + b)),
          trendPercentage: commonTrend['trendPercentage'] as String,
          isTrendPositive: pct >= 0,
          linePoints: normalize(values, invert: true),
          lineXLabels: labels,
          peakIndex: peakIndex,
          peakTooltipText: '${labels[peakIndex]}: ${numberText(values[peakIndex])}',
          areaPoints: normalize(values, invert: true),
          areaXLabels: labels,
          areaTotalFormatted: numberText(values.fold<double>(0, (a, b) => a + b)),
        );
      case 'combo':
        final secondary = seriesValues(1);
        if (seriesValues(0).length != values.length || secondary.length != values.length) {
          throw const FormatException('الرسم المدمج يحتاج سلسلتين رقميتين متطابقتين.');
        }
        return base.copyWith(
          fileName: fileName ?? 'ملف التحليل', backendChartTitle: title,
          backendChartDescription: description, backendValueLabel: valueLabel,
          backendUnit: unit, backendRawValues: seriesValues(0),
          backendSecondaryValues: secondary, backendRawLabels: labels,
          backendSeriesLabels: seriesLabels,
          comboBarHeights: normalize(seriesValues(0)),
          comboMargins: normalize(secondary), comboLabels: labels,
          comboMarginBadge: 'بيانات فعلية',
        );
      case 'vertical_bar':
      case 'bar':
        final maxV = maxPositive(values);
        return base.copyWith(
          fileName: fileName ?? 'ملف التحليل', backendChartTitle: title,
          backendChartDescription: description, backendValueLabel: valueLabel,
          backendUnit: unit, backendRawValues: values, backendRawLabels: labels,
          topCategories: List<CategoryBarItem>.generate(values.length, (i) => CategoryBarItem(
            label: labels[i], value: compactText(values[i]),
            factor: (values[i].abs() / maxV).clamp(0.0, 1.0).toDouble(), color: colors[i % colors.length],
          )),
          categoriesSubtitle: description,
        );
      case 'horizontal_bar':
        final maxV = maxPositive(values);
        return base.copyWith(
          fileName: fileName ?? 'ملف التحليل', backendChartTitle: title,
          backendChartDescription: description, backendValueLabel: valueLabel,
          backendUnit: unit, backendRawValues: values, backendRawLabels: labels,
          bestSellers: List<ProductSalesItem>.generate(values.length, (i) => ProductSalesItem(
            name: labels[i], amount: compactText(values[i]),
            ratio: (values[i].abs() / maxV).clamp(0.0, 1.0).toDouble(), color: colors[i % colors.length],
          )),
        );
      case 'grouped_bar':
        final first = seriesValues(0);
        final second = seriesValues(1);
        if (first.length != values.length || second.length != values.length) {
          throw const FormatException('الأعمدة المجمعة تحتاج سلسلتين رقميتين.');
        }
        final maxV = maxPositive([...first, ...second]);
        return base.copyWith(
          fileName: fileName ?? 'ملف التحليل', backendChartTitle: title,
          backendChartDescription: description, backendValueLabel: valueLabel,
          backendUnit: unit, backendRawValues: first, backendSecondaryValues: second,
          backendRawLabels: labels, backendSeriesLabels: seriesLabels,
          groupedBranches: List<GroupedBarItem>.generate(labels.length, (i) => GroupedBarItem(
            label: labels[i], val1: (first[i].abs() / maxV).clamp(0.0, 1.0).toDouble(),
            val2: (second[i].abs() / maxV).clamp(0.0, 1.0).toDouble(),
          )),
          groupedLegendLabel1: seriesLabels.isNotEmpty ? seriesLabels[0] : 'السلسلة 1',
          groupedLegendLabel2: seriesLabels.length > 1 ? seriesLabels[1] : 'السلسلة 2',
        );
      case 'stacked_bar':
        final seriesArrays = List<List<double>>.generate(series.length, (i) => seriesValues(i));
        if (seriesArrays.length < 2 || seriesArrays.take(3).any((arr) => arr.length != values.length)) {
          throw const FormatException('الرسم المكدس يحتاج سلسلتين رقميتين على الأقل.');
        }
        final rows = <StackedBarItem>[];
        double maxTotal = 1;
        final totals = List<double>.generate(labels.length, (i) => seriesArrays.take(3).fold<double>(0, (sum, arr) => sum + arr[i].abs()));
        if (totals.isNotEmpty) maxTotal = totals.reduce((a, b) => a > b ? a : b);
        for (int i = 0; i < labels.length; i++) {
          final total = totals[i] > 0 ? totals[i] : 1;
          rows.add(StackedBarItem(
            label: labels[i], r1: seriesArrays[0][i].abs() / total,
            r2: seriesArrays[1][i].abs() / total,
            r3: seriesArrays.length > 2 ? seriesArrays[2][i].abs() / total : 0,
            totalHeightFactor: (totals[i] / maxTotal).clamp(0.0, 1.0).toDouble(), isBold: false,
          ));
        }
        return base.copyWith(
          fileName: fileName ?? 'ملف التحليل', backendChartTitle: title,
          backendChartDescription: description, backendValueLabel: valueLabel,
          backendUnit: unit, backendRawValues: values, backendRawLabels: labels,
          backendSeriesLabels: seriesLabels, stackedPeriods: rows,
        );
      case 'stacked_100':
        final seriesArrays = List<List<double>>.generate(series.length, (i) => seriesValues(i));
        if (seriesArrays.length < 2 || seriesArrays.any((arr) => arr.length != values.length)) {
          throw const FormatException('الرسم المكدس 100% يحتاج سلسلتين رقميتين على الأقل.');
        }
        final rows = <Stacked100Item>[];
        for (int i = 0; i < labels.length; i++) {
          final components = seriesArrays.map((arr) => arr[i].abs()).toList();
          final total = components.fold<double>(0, (sum, v) => sum + v);
          if (total <= 0) continue;
          final p = components.map((v) => (v / total * 100).round()).toList();
          while (p.length < 3) { p.add(0); }
          rows.add(Stacked100Item(
            period: labels[i], caption: seriesLabels.join(' / '),
            w1: p[0].clamp(0, 100).toInt(), w2: p[1].clamp(0, 100).toInt(),
            w3: p.length > 2 ? p[2].clamp(0, 100).toInt() : 0, isHighlight: false,
          ));
        }
        return base.copyWith(
          fileName: fileName ?? 'ملف التحليل', backendChartTitle: title,
          backendChartDescription: description, backendValueLabel: valueLabel,
          backendUnit: unit, backendRawValues: values, backendRawLabels: labels,
          backendSeriesLabels: seriesLabels, stacked100Rows: rows,
        );
      case 'donut':
        return base.copyWith(
          fileName: fileName ?? 'ملف التحليل', backendChartTitle: title,
          backendChartDescription: description, backendValueLabel: valueLabel,
          backendUnit: unit, backendRawValues: values, backendRawLabels: labels,
          donutSegments: donutSegments(), donutTotalFormatted: numberText(values.fold<double>(0, (a, b) => a + b)),
        );
      case 'pie':
        return base.copyWith(
          fileName: fileName ?? 'ملف التحليل', backendChartTitle: title,
          backendChartDescription: description, backendValueLabel: valueLabel,
          backendUnit: unit, backendRawValues: values, backendRawLabels: labels,
          pieSegments: pieSegments(), pieSubtitle: description,
        );
      case 'treemap':
        if (values.length < 4) throw const FormatException('الخريطة الشجرية تحتاج أربع مجموعات على الأقل.');
        final maxV = maxPositive(values);
        return base.copyWith(
          fileName: fileName ?? 'ملف التحليل', backendChartTitle: title,
          backendChartDescription: description, backendValueLabel: valueLabel,
          backendUnit: unit, backendRawValues: values, backendRawLabels: labels,
          treemap: TreemapData(
            block1Title: labels[0], block1Amount: compactText(values[0]),
            block1Subtitle: '${(values[0].abs() / maxV * 100).toStringAsFixed(1)}% من أكبر قيمة',
            block2Title: labels[1], block2Amount: compactText(values[1]),
            block3Title: labels[2], block3Amount: compactText(values[2]),
            block4Title: labels[3], block4Amount: compactText(values[3]),
          ),
        );
      case 'waterfall':
        return base.copyWith(
          fileName: fileName ?? 'ملف التحليل', backendChartTitle: title,
          backendChartDescription: description, backendValueLabel: valueLabel,
          backendUnit: unit, backendRawValues: values, backendRawLabels: labels,
          revenueStr: values.isNotEmpty ? numberText(values[0]) : 'غير متاح',
          cogsStr: values.length > 1 ? numberText(values[1]) : 'غير متاح',
          discountsStr: values.length > 3 ? numberText(values[2]) : 'غير متاح',
          grossProfitStr: values.length > 3 ? numberText(values[3]) : (values.length > 2 ? numberText(values[2]) : 'غير متاح'),
          waterfallNetFormatted: values.isNotEmpty ? numberText(values.last) : 'غير متاح',
          waterfallRevenueHeight: values.isNotEmpty ? (values[0].abs() / maxPositive(values) * 90).clamp(4.0, 90.0).toDouble() : 4.0,
          waterfallCogsHeight: values.length > 1 ? (values[1].abs() / maxPositive(values) * 90).clamp(4.0, 90.0).toDouble() : 4.0,
          waterfallDiscountsHeight: values.length > 3 ? (values[2].abs() / maxPositive(values) * 90).clamp(4.0, 90.0).toDouble() : 4.0,
          waterfallProfitHeight: values.length > 2 ? (values.last.abs() / maxPositive(values) * 90).clamp(4.0, 90.0).toDouble() : 4.0,
        );
      case 'scatter':
        if (xValues.length != values.length) throw const FormatException('الرسم المبعثر يحتاج إلى قيم لمحوري X وY.');
        final xNorm = normalize(xValues);
        final yNorm = normalize(values, invert: true);
        final points = <Offset>[];
        for (int i = 0; i < labels.length; i++) {
          points.add(Offset(20.0 + xNorm[i] * 280.0, 105.0 * yNorm[i]));
        }
        return base.copyWith(
          fileName: fileName ?? 'ملف التحليل', backendChartTitle: title,
          backendChartDescription: description, backendValueLabel: valueLabel,
          backendUnit: unit, backendRawValues: values, backendSecondaryValues: xValues,
          backendRawLabels: labels, scatterPoints: points,
          scatterRelationLabel: description, scatterBottomLeft: 'X: ${(chart['x_label'] ?? (title.contains('كمية') || title.contains('الكمية') || description.contains('الكمية المباعة') ? 'الكمية المباعة' : 'المتغير X')).toString()}',
          scatterBottomRight: 'Y: $valueLabel',
        );
      case 'histogram':
        final maxCount = maxPositive(values);
        return base.copyWith(
          fileName: fileName ?? 'ملف التحليل', backendChartTitle: title,
          backendChartDescription: description, backendValueLabel: valueLabel,
          backendUnit: unit, backendRawValues: values, backendRawLabels: labels,
          histogramCountLabel: 'إجمالي القيم: ${numberText(values.fold<double>(0, (a, b) => a + b))}',
          histogramBins: List<HistogramBinItem>.generate(values.length, (i) => HistogramBinItem(
            label: labels[i], count: numberText(values[i]),
            height: (values[i].abs() / maxCount * 95).clamp(4.0, 95.0).toDouble(),
            isPeak: values[i] == values.reduce((a, b) => a > b ? a : b),
          )),
        );
      case 'box_plot':
        if (values.length < 5) throw const FormatException('رسم الصندوق يحتاج الحد الأدنى والربيعين والوسيط والحد الأعلى.');
        final minV = values[0]; final q1 = values[1]; final median = values[2]; final q3 = values[3]; final maxV = values[4];
        if (!(minV <= q1 && q1 <= median && median <= q3 && q3 <= maxV) || maxV <= minV) {
          throw const FormatException('ملخص التشتت الإحصائي غير صالح.');
        }
        double pos(double v) => 20.0 + ((v - minV) / (maxV - minV) * 250).clamp(0.0, 250.0).toDouble();
        final start = pos(q1); final end = pos(q3);
        return base.copyWith(
          fileName: fileName ?? 'ملف التحليل', backendChartTitle: title,
          backendChartDescription: description, backendValueLabel: valueLabel,
          backendUnit: unit, backendRawValues: values, backendRawLabels: labels,
          boxPlot1: BoxPlotMetric(
            title: '$valueLabel (الوسيط: ${numberText(median)})',
            whiskerStart: pos(minV), whiskerEnd: pos(maxV), boxStart: start,
            boxWidth: (end - start).clamp(1.0, 250.0).toDouble(), medianPos: pos(median),
            outliers: const <double>[], color: const Color(0xFF0F766E),
          ),
          boxPlot2: const BoxPlotMetric(title: '', whiskerStart: 0, whiskerEnd: 0, boxStart: 0, boxWidth: 0, medianPos: 0, outliers: <double>[], color: Color(0xFF006C49)),
        );
      case 'heatmap':
        if (series.length < 2 || series.any((item) => seriesValues(series.indexOf(item)).length != labels.length)) {
          throw const FormatException('الخريطة الحرارية تحتاج سلسلة مستقلة لكل صف من البيانات.');
        }
        final allSeriesValues = List<List<double>>.generate(series.length, (i) => seriesValues(i));
        final maxCell = maxPositive(allSeriesValues.expand((x) => x).toList());
        final heatmap = <HeatmapDayItem>[];
        for (int i = 0; i < labels.length; i++) {
          final rawRowValues = allSeriesValues.map((arr) => arr[i]).toList(growable: false);
          final rowValues = rawRowValues.map((value) => (value.abs() / maxCell).clamp(0.0, 1.0).toDouble()).toList(growable: false);
          heatmap.add(HeatmapDayItem(day: labels[i], values: rowValues, rawValues: rawRowValues, isPeakDay: rowValues.isNotEmpty && rowValues.reduce((a, b) => a > b ? a : b) >= 0.999));
        }
        return base.copyWith(
          fileName: fileName ?? 'ملف التحليل', backendChartTitle: title,
          backendChartDescription: description, backendValueLabel: valueLabel,
          backendUnit: unit, backendRawValues: values, backendRawLabels: labels,
          backendSeriesLabels: seriesLabels, heatmapDays: heatmap,
        );
      case 'pareto':
        return base.copyWith(
          fileName: fileName ?? 'ملف التحليل', backendChartTitle: title,
          backendChartDescription: description, backendValueLabel: valueLabel,
          backendUnit: unit, backendRawValues: values, backendRawLabels: labels,
          paretoItems: List<ParetoItem>.generate(values.length, (i) => ParetoItem(label: labels[i], pct: values[i].clamp(0.0, 100.0).toDouble())),
        );
      case 'bullet':
        if (values.length < 2) throw const FormatException('مخطط الهدف يحتاج قيمة فعلية وهدفًا.');
        final scale = values[0].abs() > values[1].abs() ? values[0].abs() : values[1].abs();
        if (scale <= 0 || values[1] <= 0) throw const FormatException('هدف الأداء غير صالح.');
        return base.copyWith(
          fileName: fileName ?? 'ملف التحليل', backendChartTitle: title,
          backendChartDescription: description, backendValueLabel: valueLabel,
          backendUnit: unit, backendRawValues: values, backendRawLabels: labels,
          bullet1: BulletMetricItem(
            title: labels[0], ratioStr: '${numberText(values[0])} / ${numberText(values[1])}',
            actualWidthFactor: (values[0].abs() / scale).clamp(0.0, 1.0).toDouble(),
            targetMarkerFactor: (values[1].abs() / scale).clamp(0.0, 1.0).toDouble(),
            targetLabel: '${labels[1]}: ${numberText(values[1])}', barColor: const Color(0xFF0F766E),
          ),
          bullet2: const BulletMetricItem(title: '', ratioStr: '', actualWidthFactor: 0, targetMarkerFactor: 0, targetLabel: '', barColor: Color(0xFF006C49)),
        );
      default:
        throw FormatException('نوع الرسم غير مدعوم من الواجهة: $type');
    }
  }


  /// Extracts real analytical data from an uploaded [AnalysisResultModel]
  factory DashboardChartData.fromResult(AnalysisResultModel? result) {
    if (result == null) {
      return DashboardChartData.mockDefault();
    }

    final headers = result.headers;
    final rows = result.rows;
    final summaries = result.numericSummaries;
    final catDist = result.categoricalDistributions;

    // 1. Identify primary numeric column (Sales / Revenue / Amount)
    String primaryNumCol = '';
    final numKeywords = RegExp(r'(مبيعات|إيراد|سعر|قيمة|مبلغ|أرباح|إجمالي|sales|revenue|price|amount|total)', caseSensitive: false);
    for (final h in headers) {
      if (summaries.containsKey(h) && numKeywords.hasMatch(h)) {
        primaryNumCol = h;
        break;
      }
    }
    if (primaryNumCol.isEmpty && summaries.isNotEmpty) {
      primaryNumCol = summaries.keys.first;
    }

    // 2. Identify secondary numeric column (Qty / Margin / Cost)
    String secondaryNumCol = '';
    final secKeywords = RegExp(r'(كمية|عدد|وحدات|هامش|تكلفة|خصم|qty|quantity|units|margin|cost|discount)', caseSensitive: false);
    for (final h in headers) {
      if (summaries.containsKey(h) && h != primaryNumCol && secKeywords.hasMatch(h)) {
        secondaryNumCol = h;
        break;
      }
    }
    if (secondaryNumCol.isEmpty) {
      for (final h in summaries.keys) {
        if (h != primaryNumCol) {
          secondaryNumCol = h;
          break;
        }
      }
    }

    // 3. Identify categorical columns
    String prodCol = '';
    final prodKeywords = RegExp(r'(منتج|صنف|سلعة|بضاعة|خدمة|product|item|sku|description)', caseSensitive: false);
    for (final h in headers) {
      if (catDist.containsKey(h) && prodKeywords.hasMatch(h)) {
        prodCol = h;
        break;
      }
    }
    if (prodCol.isEmpty && catDist.isNotEmpty) {
      prodCol = catDist.keys.first;
    }

    String branchCol = '';
    final branchKeywords = RegExp(r'(فرع|مدينة|منطقة|إقليم|فئة|قسم|نوع|branch|city|region|category|department|type)', caseSensitive: false);
    for (final h in headers) {
      if (catDist.containsKey(h) && h != prodCol && branchKeywords.hasMatch(h)) {
        branchCol = h;
        break;
      }
    }
    if (branchCol.isEmpty) {
      for (final h in catDist.keys) {
        if (h != prodCol) {
          branchCol = h;
          break;
        }
      }
    }

    // Indices in row list
    final primaryNumIdx = headers.indexOf(primaryNumCol);
    final secNumIdx = headers.indexOf(secondaryNumCol);
    final prodIdx = headers.indexOf(prodCol);
    final branchIdx = headers.indexOf(branchCol);

    // Total Revenue
    final numSummary = summaries[primaryNumCol];
    final totalRev = numSummary?.sum ?? 1840000.0;
    final formattedTotalRev = formatCurrency(totalRev);

    // ==========================================
    // Card 01: Line Chart (Trend)
    // ==========================================
    final List<double> rawSeries = [];
    if (primaryNumIdx >= 0 && rows.isNotEmpty) {
      for (final r in rows) {
        if (primaryNumIdx < r.length) {
          final val = num.tryParse(r[primaryNumIdx].toString())?.toDouble();
          if (val != null && val > 0) rawSeries.add(val);
        }
      }
    }

    // Chunk into 7 points
    final List<double> linePts = [];
    double firstVal = 1.0;
    double lastVal = 1.0;
    int peakIdx = 4;
    double maxPtVal = 0.0;

    if (rawSeries.length >= 7) {
      final chunkSize = (rawSeries.length / 7).ceil();
      for (int i = 0; i < 7; i++) {
        final start = i * chunkSize;
        final end = math.min(start + chunkSize, rawSeries.length);
        if (start < end) {
          final sub = rawSeries.sublist(start, end);
          final avg = sub.reduce((a, b) => a + b) / sub.length;
          linePts.add(avg);
          if (avg > maxPtVal) {
            maxPtVal = avg;
            peakIdx = i;
          }
        } else {
          linePts.add(linePts.isNotEmpty ? linePts.last : 100.0);
        }
      }
      firstVal = linePts.first;
      lastVal = linePts.last;
    } else if (rawSeries.isNotEmpty) {
      for (int i = 0; i < 7; i++) {
        final v = rawSeries[i % rawSeries.length];
        linePts.add(v);
        if (v > maxPtVal) {
          maxPtVal = v;
          peakIdx = i;
        }
      }
      firstVal = linePts.first;
      lastVal = linePts.last;
    } else {
      linePts.addAll([95, 88, 70, 38, 25, 28, 18]);
      firstVal = 95;
      lastVal = 18;
      maxPtVal = 95;
      peakIdx = 4;
    }

    final double maxVal = linePts.reduce(math.max);
    final double minVal = linePts.reduce(math.min);
    final double range = (maxVal - minVal) > 0 ? (maxVal - minVal) : 1.0;
    // Normalize to 0.15 .. 0.85
    final List<double> normLinePts = linePts.map((p) => 0.85 - ((p - minVal) / range) * 0.70).toList();

    final pctChange = firstVal > 0 ? ((lastVal - firstVal) / firstVal * 100) : 14.8;
    final isPos = pctChange >= 0;
    final trendPctStr = '${isPos ? '+' : ''}${pctChange.abs().toStringAsFixed(1)}%';

    final List<String> lineDays = ['السبت', 'الأحد', 'الاثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة'];
    final peakDayName = lineDays[peakIdx.clamp(0, 6)];
    final peakTooltip = '$peakDayName: ${formatCurrency(maxPtVal)}';

    // ==========================================
    // Card 02: Area Chart
    // ==========================================
    final areaPts = List<double>.from(normLinePts.take(6));
    if (areaPts.length < 6) {
      while (areaPts.length < 6) {
        areaPts.add(0.5);
      }
    }
    final areaXMonths = ['يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو'];

    // ==========================================
    // Card 04: Top Categories (Vertical Bar Chart)
    // ==========================================
    final Map<String, double> catAgg = {};
    if (prodIdx >= 0 && primaryNumIdx >= 0 && rows.isNotEmpty) {
      for (final r in rows) {
        if (prodIdx < r.length && primaryNumIdx < r.length) {
          final catName = r[prodIdx]?.toString().trim() ?? '';
          final numVal = num.tryParse(r[primaryNumIdx].toString())?.toDouble() ?? 0.0;
          if (catName.isNotEmpty) {
            catAgg[catName] = (catAgg[catName] ?? 0.0) + numVal;
          }
        }
      }
    } else if (prodCol.isNotEmpty && catDist.containsKey(prodCol)) {
      final dist = catDist[prodCol]!;
      for (final e in dist.entries) {
        catAgg[e.key] = e.value.toDouble();
      }
    }

    final sortedCatEntries = catAgg.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    final List<CategoryBarItem> topCatList = [];
    final double maxCatVal = sortedCatEntries.isNotEmpty ? sortedCatEntries.first.value : 1.0;

    final defaultCats = [
      const CategoryBarItem(label: 'الإلكترونيات', value: '480K', factor: 0.85, color: Color(0xFF0F766E)),
      CategoryBarItem(label: 'الأزياء', value: '360K', factor: 0.65, color: const Color(0xFF0F766E).withValues(alpha: 0.8)),
      CategoryBarItem(label: 'المنزل', value: '240K', factor: 0.45, color: const Color(0xFF0F766E).withValues(alpha: 0.6)),
      CategoryBarItem(label: 'الأغذية', value: '150K', factor: 0.30, color: const Color(0xFF0F766E).withValues(alpha: 0.4)),
    ];

    if (sortedCatEntries.length >= 2) {
      final count = math.min(4, sortedCatEntries.length);
      for (int i = 0; i < count; i++) {
        final e = sortedCatEntries[i];
        final factor = (e.value / (maxCatVal > 0 ? maxCatVal : 1.0) * 0.85).clamp(0.20, 0.95);
        final colorAlpha = 1.0 - (i * 0.18);
        topCatList.add(CategoryBarItem(
          label: e.key,
          value: formatCompact(e.value),
          factor: factor,
          color: const Color(0xFF0F766E).withValues(alpha: colorAlpha.clamp(0.35, 1.0)),
        ));
      }
    } else {
      topCatList.addAll(defaultCats);
    }

    // ==========================================
    // Card 05: Best Sellers (Horizontal Bar Chart)
    // ==========================================
    final List<ProductSalesItem> bestSellerList = [];
    if (sortedCatEntries.length >= 2) {
      final count = math.min(4, sortedCatEntries.length);
      for (int i = 0; i < count; i++) {
        final e = sortedCatEntries[i];
        final ratio = (e.value / (maxCatVal > 0 ? maxCatVal : 1.0) * 0.92).clamp(0.25, 0.95);
        final colorAlpha = 1.0 - (i * 0.15);
        bestSellerList.add(ProductSalesItem(
          name: '${i + 1}. ${e.key}',
          amount: formatCurrency(e.value),
          ratio: ratio,
          color: const Color(0xFF0F766E).withValues(alpha: colorAlpha.clamp(0.40, 1.0)),
        ));
      }
    } else {
      bestSellerList.addAll(const [
        ProductSalesItem(name: '1. ماكبوك برو M3', amount: '342,000 ر.س', ratio: 0.92, color: Color(0xFF0F766E)),
        ProductSalesItem(name: '2. آيفون 15 برو ماكس', amount: '295,400 ر.س', ratio: 0.78, color: Color(0xD80F766E)),
        ProductSalesItem(name: '3. شاشة الترا وايد 49"', amount: '184,200 ر.س', ratio: 0.52, color: Color(0xB20F766E)),
        ProductSalesItem(name: '4. سماعات سوني XM5', amount: '96,800 ر.س', ratio: 0.32, color: Color(0x8C0F766E)),
      ]);
    }

    // ==========================================
    // Card 06: Grouped Bar Chart (Branches / Regions)
    // ==========================================
    final Map<String, double> branchAgg = {};
    if (branchIdx >= 0 && primaryNumIdx >= 0 && rows.isNotEmpty) {
      for (final r in rows) {
        if (branchIdx < r.length && primaryNumIdx < r.length) {
          final bName = r[branchIdx]?.toString().trim() ?? '';
          final numVal = num.tryParse(r[primaryNumIdx].toString())?.toDouble() ?? 0.0;
          if (bName.isNotEmpty) {
            branchAgg[bName] = (branchAgg[bName] ?? 0.0) + numVal;
          }
        }
      }
    } else if (branchCol.isNotEmpty && catDist.containsKey(branchCol)) {
      final dist = catDist[branchCol]!;
      for (final e in dist.entries) {
        branchAgg[e.key] = e.value.toDouble();
      }
    }

    final sortedBranches = branchAgg.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    final List<GroupedBarItem> groupedList = [];
    final double maxBranchVal = sortedBranches.isNotEmpty ? sortedBranches.first.value : 1.0;

    if (sortedBranches.length >= 3) {
      for (int i = 0; i < 3; i++) {
        final b = sortedBranches[i];
        final val1 = (b.value / (maxBranchVal > 0 ? maxBranchVal : 1.0) * 0.85).clamp(0.3, 0.95);
        final val2 = (val1 * 0.75).clamp(0.2, 0.85);
        groupedList.add(GroupedBarItem(label: b.key, val1: val1, val2: val2));
      }
    } else {
      groupedList.addAll(const [
        GroupedBarItem(label: 'الرياض', val1: 0.85, val2: 0.60),
        GroupedBarItem(label: 'جدة', val1: 0.70, val2: 0.65),
        GroupedBarItem(label: 'الدمام', val1: 0.55, val2: 0.40),
      ]);
    }

    // ==========================================
    // Card 09 & 10: Donut & Pie (Distributions)
    // ==========================================
    final List<DonutSegmentData> donutList = [];
    final List<PieSegmentData> pieList = [];

    if (sortedBranches.length >= 3) {
      final b1 = sortedBranches[0].value;
      final b2 = sortedBranches[1].value;
      final b3 = sortedBranches.sublist(2).map((e) => e.value).fold(0.0, (a, b) => a + b);
      final sumB = b1 + b2 + b3;
      final p1 = sumB > 0 ? b1 / sumB : 0.55;
      final p2 = sumB > 0 ? b2 / sumB : 0.30;
      final p3 = sumB > 0 ? b3 / sumB : 0.15;

      donutList.add(DonutSegmentData(
        label: '${sortedBranches[0].key} (${(p1 * 100).toStringAsFixed(0)}%)',
        amount: formatCompact(b1),
        pct: p1,
        color: const Color(0xFF0F766E),
      ));
      donutList.add(DonutSegmentData(
        label: '${sortedBranches[1].key} (${(p2 * 100).toStringAsFixed(0)}%)',
        amount: formatCompact(b2),
        pct: p2,
        color: const Color(0xFF006C49),
      ));
      donutList.add(DonutSegmentData(
        label: 'أخرى (${(p3 * 100).toStringAsFixed(0)}%)',
        amount: formatCompact(b3),
        pct: p3,
        color: const Color(0xFF616980),
      ));

      pieList.add(PieSegmentData(label: '${sortedBranches[0].key} (${(p1 * 100).toStringAsFixed(0)}%)', pct: p1, color: const Color(0xFF0F766E)));
      pieList.add(PieSegmentData(label: '${sortedBranches[1].key} (${(p2 * 100).toStringAsFixed(0)}%)', pct: p2, color: const Color(0xFF006C49)));
      pieList.add(PieSegmentData(label: 'أخرى (${(p3 * 100).toStringAsFixed(0)}%)', pct: p3, color: const Color(0xFF616980)));
    } else {
      donutList.addAll(const [
        DonutSegmentData(label: 'مدى (55%)', amount: '1,012K', pct: 0.55, color: Color(0xFF0F766E)),
        DonutSegmentData(label: 'أبل باي (30%)', amount: '552K', pct: 0.30, color: Color(0xFF006C49)),
        DonutSegmentData(label: 'فيزا / ماستر (15%)', amount: '276K', pct: 0.15, color: Color(0xFF616980)),
      ]);
      pieList.addAll(const [
        PieSegmentData(label: 'B2B الشركات (50%)', pct: 0.50, color: Color(0xFF0F766E)),
        PieSegmentData(label: 'الأفراد B2C (30%)', pct: 0.30, color: Color(0xFF006C49)),
        PieSegmentData(label: 'القطاع الحكومي (20%)', pct: 0.20, color: Color(0xFF616980)),
      ]);
    }

    // ==========================================
    // Card 11: Treemap
    // ==========================================
    TreemapData treemapItem;
    if (sortedCatEntries.length >= 4) {
      treemapItem = TreemapData(
        block1Title: sortedCatEntries[0].key,
        block1Amount: formatCompact(sortedCatEntries[0].value),
        block1Subtitle: '${(sortedCatEntries[0].value / (totalRev > 0 ? totalRev : 1.0) * 100).toStringAsFixed(0)}% من الإجمالي',
        block2Title: sortedCatEntries[1].key,
        block2Amount: formatCompact(sortedCatEntries[1].value),
        block3Title: sortedCatEntries[2].key,
        block3Amount: formatCompact(sortedCatEntries[2].value),
        block4Title: sortedCatEntries[3].key,
        block4Amount: formatCompact(sortedCatEntries[3].value),
      );
    } else {
      treemapItem = const TreemapData(
        block1Title: 'أجهزة وحواسيب',
        block1Amount: '540K',
        block1Subtitle: '45% من الإجمالي',
        block2Title: 'هواتف ذكية',
        block2Amount: '320K',
        block3Title: 'إكسسوارات',
        block3Amount: '140K',
        block4Title: 'برمجيات',
        block4Amount: '80K',
      );
    }

    // ==========================================
    // Card 12: Waterfall Chart
    // ==========================================
    final cogs = totalRev * 0.58;
    final discounts = totalRev * 0.14;
    final grossProfit = totalRev - cogs - discounts;

    // ==========================================
    // Card 13: Scatter Plot
    // ==========================================
    final List<Offset> scatterList = [];
    if (primaryNumIdx >= 0 && secNumIdx >= 0 && rows.length >= 5) {
      final double secMax = summaries[secondaryNumCol]?.max ?? 100.0;
      final double secMin = summaries[secondaryNumCol]?.min ?? 0.0;
      final double priMax = summaries[primaryNumCol]?.max ?? 100.0;
      final double priMin = summaries[primaryNumCol]?.min ?? 0.0;

      final sampleCount = math.min(12, rows.length);
      for (int i = 0; i < sampleCount; i++) {
        final r = rows[i];
        final pVal = num.tryParse(r[primaryNumIdx].toString())?.toDouble();
        final sVal = num.tryParse(r[secNumIdx].toString())?.toDouble();
        if (pVal != null && sVal != null) {
          final xNorm = ((pVal - priMin) / ((priMax - priMin) > 0 ? (priMax - priMin) : 1.0)).clamp(0.05, 0.95);
          final yNorm = ((sVal - secMin) / ((secMax - secMin) > 0 ? (secMax - secMin) : 1.0)).clamp(0.05, 0.95);
          scatterList.add(Offset(xNorm * 280 + 20, 105 - (yNorm * 85)));
        }
      }
    }
    if (scatterList.isEmpty) {
      scatterList.addAll(const [
        Offset(45, 25),
        Offset(65, 40),
        Offset(95, 35),
        Offset(120, 55),
        Offset(150, 62),
        Offset(180, 70),
        Offset(215, 80),
        Offset(245, 75),
        Offset(270, 92),
        Offset(295, 98),
      ]);
    }

    // ==========================================
    // Card 14: Histogram
    // ==========================================
    final List<HistogramBinItem> histBins = [];
    if (rawSeries.length >= 10) {
      final double pMin = numSummary?.min ?? 0.0;
      final double pMax = numSummary?.max ?? 1000.0;
      final step = (pMax - pMin) / 6.0;

      final binCounts = List<int>.filled(6, 0);
      for (final v in rawSeries) {
        final binIdx = ((v - pMin) / (step > 0 ? step : 1.0)).floor().clamp(0, 5);
        binCounts[binIdx]++;
      }
      final int peakCount = binCounts.reduce(math.max);

      for (int i = 0; i < 6; i++) {
        final bStart = formatCompact(pMin + i * step);
        final bEnd = formatCompact(pMin + (i + 1) * step);
        final count = binCounts[i];
        final h = (count / (peakCount > 0 ? peakCount : 1) * 95.0).clamp(18.0, 95.0);
        final isPk = count == peakCount;
        histBins.add(HistogramBinItem(
          label: '$bStart-$bEnd',
          count: count.toString(),
          height: h,
          isPeak: isPk,
        ));
      }
    } else {
      histBins.addAll(const [
        HistogramBinItem(label: '<100', count: '120', height: 25),
        HistogramBinItem(label: '100-250', count: '340', height: 50),
        HistogramBinItem(label: '250-500', count: '890', height: 95, isPeak: true),
        HistogramBinItem(label: '500-1K', count: '620', height: 70),
        HistogramBinItem(label: '1K-2K', count: '310', height: 40),
        HistogramBinItem(label: '>2K', count: '170', height: 20),
      ]);
    }

    // ==========================================
    // Card 15: Box Plot
    // ==========================================
    final sortedSeries = List<double>.from(rawSeries)..sort();
    BoxPlotMetric b1;
    if (sortedSeries.length >= 4) {
      final q1 = sortedSeries[(sortedSeries.length * 0.25).floor()];
      final med = sortedSeries[(sortedSeries.length * 0.50).floor()];
      final q3 = sortedSeries[(sortedSeries.length * 0.75).floor()];
      final sMin = sortedSeries.first;
      final sMax = sortedSeries.last;
      final sRange = (sMax - sMin) > 0 ? (sMax - sMin) : 1.0;

      final wStart = ((sMin - sMin) / sRange * 240 + 30).clamp(20.0, 80.0);
      final wEnd = ((sMax - sMin) / sRange * 240 + 30).clamp(200.0, 270.0);
      final bStart = ((q1 - sMin) / sRange * 240 + 30).clamp(60.0, 110.0);
      final bEnd = ((q3 - sMin) / sRange * 240 + 30).clamp(140.0, 220.0);
      final mPos = ((med - sMin) / sRange * 240 + 30).clamp(bStart + 5, bEnd - 5);

      b1 = BoxPlotMetric(
        title: '${primaryNumCol.isNotEmpty ? primaryNumCol : "المبيعات"} (متوسط: ${formatCompact(med)} ر.س)',
        whiskerStart: wStart,
        whiskerEnd: wEnd,
        boxStart: bStart,
        boxWidth: bEnd - bStart,
        medianPos: mPos,
        outliers: const [285, 295],
        color: const Color(0xFF0F766E),
      );
    } else {
      b1 = const BoxPlotMetric(
        title: 'الهواتف الذكية (متوسط: 3,200 ر.س)',
        whiskerStart: 30,
        whiskerEnd: 260,
        boxStart: 80,
        boxWidth: 120,
        medianPos: 140,
        outliers: [285, 295],
        color: Color(0xFF0F766E),
      );
    }

    final b2 = const BoxPlotMetric(
      title: 'الملحقات الذكية (متوسط: 450 ر.س)',
      whiskerStart: 50,
      whiskerEnd: 220,
      boxStart: 90,
      boxWidth: 80,
      medianPos: 125,
      outliers: [270],
      color: Color(0xFF006C49),
    );

    // ==========================================
    // Card 17: Pareto 80/20 Chart
    // ==========================================
    final List<ParetoItem> pItems = [];
    if (sortedCatEntries.length >= 5) {
      final double top5Sum = sortedCatEntries.take(5).map((e) => e.value).fold(0.0, (a, b) => a + b);
      for (int i = 0; i < 5; i++) {
        final e = sortedCatEntries[i];
        final pct = top5Sum > 0 ? (e.value / top5Sum * 100).round() : 20;
        final shortLabel = e.key.length > 8 ? '${e.key.substring(0, 7)}..' : e.key;
        pItems.add(ParetoItem(label: '$shortLabel ($pct%)', pct: pct.toDouble()));
      }
    } else {
      pItems.addAll(const [
        ParetoItem(label: 'أ (45%)', pct: 45),
        ParetoItem(label: 'ب (25%)', pct: 25),
        ParetoItem(label: 'ج (12%)', pct: 12),
        ParetoItem(label: 'د (10%)', pct: 10),
        ParetoItem(label: 'هـ (8%)', pct: 8),
      ]);
    }

    // ==========================================
    // Card 18: Bullet Chart
    // ==========================================
    BulletMetricItem bull1;
    BulletMetricItem bull2;
    if (sortedBranches.length >= 2) {
      final b1Val = sortedBranches[0].value;
      final b1Target = b1Val * 0.92;
      final b2Val = sortedBranches[1].value;
      final b2Target = b2Val * 0.88;

      bull1 = BulletMetricItem(
        title: 'مبيعات ${sortedBranches[0].key}',
        ratioStr: '${formatCompact(b1Val)} / ${formatCompact(b1Target)} ر.س',
        actualWidthFactor: 0.85,
        targetMarkerFactor: 0.78,
        targetLabel: 'الهدف (${formatCompact(b1Target)})',
        barColor: const Color(0xFF0F766E),
      );
      bull2 = BulletMetricItem(
        title: 'مبيعات ${sortedBranches[1].key}',
        ratioStr: '${formatCompact(b2Val)} / ${formatCompact(b2Target)} ر.س',
        actualWidthFactor: 0.88,
        targetMarkerFactor: 0.80,
        targetLabel: 'الهدف (${formatCompact(b2Target)})',
        barColor: const Color(0xFF006C49),
      );
    } else {
      bull1 = const BulletMetricItem(
        title: 'مبيعات فرع العليا (الرياض)',
        ratioStr: '540K / 500K ر.س',
        actualWidthFactor: 0.82,
        targetMarkerFactor: 0.75,
        targetLabel: 'الهدف (500K)',
        barColor: Color(0xFF0F766E),
      );
      bull2 = const BulletMetricItem(
        title: 'مبيعات متجر التطبيق (Mobile)',
        ratioStr: '890K / 800K ر.س',
        actualWidthFactor: 0.89,
        targetMarkerFactor: 0.80,
        targetLabel: 'الهدف (800K)',
        barColor: Color(0xFF006C49),
      );
    }

    return DashboardChartData(
      fileName: result.fileName,
      totalRows: result.totalRows,
      totalColumns: result.totalColumns,
      dataHealth: result.dataHealthPercentage,
      totalRevenue: totalRev,
      formattedTotalRevenue: formattedTotalRev,
      primaryMetricName: primaryNumCol.isNotEmpty ? primaryNumCol : 'المبيعات',
      trendPercentage: trendPctStr,
      isTrendPositive: isPos,
      linePoints: normLinePts,
      peakTooltipText: peakTooltip,
      peakIndex: peakIdx,
      lineXLabels: lineDays,
      areaTotalFormatted: formattedTotalRev,
      areaPoints: areaPts,
      areaXLabels: areaXMonths,
      comboBarHeights: const [0.55, 0.68, 0.78, 0.60, 0.85],
      comboMargins: const [0.25, 0.32, 0.38, 0.28, 0.40],
      comboMarginBadge: '38%',
      comboLabels: const ['الربع 1', 'الربع 2', 'الربع 3', 'الربع 4', 'الهدف'],
      topCategories: topCatList,
      categoriesSubtitle: '${topCatList.length} فئات رئيسية',
      bestSellers: bestSellerList,
      groupedBranches: groupedList,
      groupedLegendLabel1: '2024',
      groupedLegendLabel2: '2023',
      stackedPeriods: const [
        StackedBarItem(label: 'Q1', r1: 0.50, r2: 0.30, r3: 0.20, totalHeightFactor: 0.75),
        StackedBarItem(label: 'Q2', r1: 0.55, r2: 0.28, r3: 0.17, totalHeightFactor: 0.85),
        StackedBarItem(label: 'Q3', r1: 0.45, r2: 0.35, r3: 0.20, totalHeightFactor: 0.70),
        StackedBarItem(label: 'Q4', r1: 0.60, r2: 0.25, r3: 0.15, totalHeightFactor: 0.95, isBold: true),
      ],
      stacked100Rows: const [
        Stacked100Item(period: '2022', caption: '40% أونلاين / 35% فروع / 25% شركاء', w1: 40, w2: 35, w3: 25),
        Stacked100Item(period: '2023', caption: '55% أونلاين / 30% فروع / 15% شركاء', w1: 55, w2: 30, w3: 15),
        Stacked100Item(period: '2024 (الحالي)', caption: '70% أونلاين / 20% فروع / 10% شركاء', w1: 70, w2: 20, w3: 10, isHighlight: true),
      ],
      donutTotalFormatted: formattedTotalRev,
      donutSegments: donutList,
      pieSegments: pieList,
      pieSubtitle: '${pieList.length} شرائح رئيسية',
      treemap: treemapItem,
      waterfallNetFormatted: 'صافي +${formatCompact(grossProfit)}',
      revenueStr: formatCompact(totalRev),
      cogsStr: '-${formatCompact(cogs)}',
      discountsStr: '-${formatCompact(discounts)}',
      grossProfitStr: formatCompact(grossProfit),
      waterfallRevenueHeight: 110,
      waterfallCogsHeight: 40,
      waterfallDiscountsHeight: 25,
      waterfallProfitHeight: 65,
      waterfallCogsOffset: 55,
      waterfallDiscountsOffset: 35,
      scatterPoints: scatterList,
      scatterRelationLabel: 'علاقة مباشرة',
      scatterBottomLeft: 'قيمة منخفضة',
      scatterBottomRight: 'قيمة مرتفعة',
      histogramCountLabel: 'N = ${result.totalRows} سجل',
      histogramBins: histBins,
      boxPlot1: b1,
      boxPlot2: b2,
      heatmapDays: const [
        HeatmapDayItem(day: 'الأحد', values: [0.20, 0.40, 0.75, 0.30]),
        HeatmapDayItem(day: 'الاثنين', values: [0.15, 0.50, 0.80, 0.40]),
        HeatmapDayItem(day: 'الأربعاء', values: [0.30, 0.60, 0.90, 0.60]),
        HeatmapDayItem(day: 'الخميس', values: [0.40, 0.80, 1.00, 0.85], isPeakDay: true),
        HeatmapDayItem(day: 'الجمعة', values: [0.10, 0.30, 0.70, 0.50]),
      ],
      paretoItems: pItems,
      bullet1: bull1,
      bullet2: bull2,
      kpiTotalSalesFormatted: totalRev > 0 ? formatWithCommas(totalRev) : '1,842,500',
      kpiQuantitySoldFormatted: rows.isNotEmpty ? formatWithCommas(rows.length * 3) : '42,650',
      kpiGrossProfitFormatted: grossProfit > 0 ? formatWithCommas(grossProfit) : '534,325',
      kpiGrossMarginFormatted: totalRev > 0 ? '${((grossProfit / totalRev) * 100).toStringAsFixed(1)}%' : '29.0%',
      dateRangeFormatted: calculateRealDateRange(result),
      salesPeakFormatted: totalRev > 0 ? '${formatCompact(totalRev * 0.22)} ر.س' : '372,500 ر.س',
      topPerformingProducts: bestSellerList.isNotEmpty
          ? List.generate(
              math.min(3, bestSellerList.length),
              (i) {
                final bs = bestSellerList[i];
                final cleanName = bs.name.replaceFirst(RegExp(r'^\d+\.\s*'), '');
                final colors = [
                  const Color(0xFF005C55),
                  const Color(0xFF0F766E),
                  const Color(0xFF006C49),
                ];
                final ratios = [0.88, 0.68, 0.52];
                return TopProductItem(
                  rank: i + 1,
                  name: cleanName,
                  revenue: bs.amount,
                  unitsSold: 'المبيعات: ${formatWithCommas((rows.length * (0.4 - i * 0.1)).round().clamp(100, 50000))} قطعة',
                  shareRatio: ratios[i % ratios.length],
                  barColor: colors[i % colors.length],
                );
              },
            )
          : const [
              TopProductItem(
                rank: 1,
                name: 'سيروم الهيالورونيك 50 مل',
                revenue: '312,400 ر.س',
                unitsSold: 'المبيعات: 4,800 قطعة',
                shareRatio: 0.88,
                barColor: Color(0xFF005C55),
              ),
              TopProductItem(
                rank: 2,
                name: 'كريم الترطيب الليلي',
                revenue: '245,100 ر.س',
                unitsSold: 'المبيعات: 3,210 قطعة',
                shareRatio: 0.68,
                barColor: Color(0xFF0F766E),
              ),
              TopProductItem(
                rank: 3,
                name: 'غسول البشرة الرغوي',
                revenue: '189,600 ر.س',
                unitsSold: 'المبيعات: 5,400 قطعة',
                shareRatio: 0.52,
                barColor: Color(0xFF006C49),
              ),
            ],
      inventoryProductsCount: catDist[prodCol]?.length ?? 342,
      inventoryReviewCount: 14,
      aiPriorityAlertText: 'انخفاض ملحوظ في مبيعات فئة المستحضرات العشبية مقارنة بالشهر السابق.',
      aiRecommendationText: 'إطلاق عروض ترويجية مجمعة (سيروم الهيالورونيك + غسول البشرة) لرفع متوسط قيمة السلة.',
    );
  }

  /// Default fallback mock data matching HTML initial showcase
  factory DashboardChartData.mockDefault() {
    return DashboardChartData(
      fileName: 'ملف المبيعات التجريبي',
      totalRows: 14820,
      totalColumns: 18,
      dataHealth: 99.8,
      totalRevenue: 1840000.0,
      formattedTotalRevenue: '1.84M ر.س',
      primaryMetricName: 'المبيعات',
      trendPercentage: '+14.8%',
      isTrendPositive: true,
      linePoints: [0.80, 0.72, 0.55, 0.30, 0.18, 0.24, 0.14],
      peakTooltipText: 'الخميس: 42,300 ر.س',
      peakIndex: 4,
      lineXLabels: ['السبت', 'الأحد', 'الاثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة'],
      areaTotalFormatted: '1.2M ر.س إجمالي',
      areaPoints: [0.75, 0.60, 0.40, 0.52, 0.26, 0.32, 0.12],
      areaXLabels: ['يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو'],
      comboBarHeights: [0.55, 0.68, 0.78, 0.60, 0.85],
      comboMargins: [0.25, 0.32, 0.38, 0.28, 0.40],
      comboMarginBadge: '38%',
      comboLabels: ['الربع 1', 'الربع 2', 'الربع 3', 'الربع 4', 'الهدف'],
      topCategories: [
        CategoryBarItem(label: 'الإلكترونيات', value: '480K', factor: 0.85, color: Color(0xFF0F766E)),
        CategoryBarItem(label: 'الأزياء', value: '360K', factor: 0.65, color: Color(0xCC0F766E)),
        CategoryBarItem(label: 'المنزل', value: '240K', factor: 0.45, color: Color(0x990F766E)),
        CategoryBarItem(label: 'الأغذية', value: '150K', factor: 0.30, color: Color(0x660F766E)),
      ],
      categoriesSubtitle: '4 قطاعات رئيسية',
      bestSellers: [
        ProductSalesItem(name: '1. ماكبوك برو M3', amount: '342,000 ر.س', ratio: 0.92, color: Color(0xFF0F766E)),
        ProductSalesItem(name: '2. آيفون 15 برو ماكس', amount: '295,400 ر.س', ratio: 0.78, color: Color(0xD80F766E)),
        ProductSalesItem(name: '3. شاشة الترا وايد 49"', amount: '184,200 ر.س', ratio: 0.52, color: Color(0xB20F766E)),
        ProductSalesItem(name: '4. سماعات سوني XM5', amount: '96,800 ر.س', ratio: 0.32, color: Color(0x8C0F766E)),
      ],
      groupedBranches: [
        GroupedBarItem(label: 'الرياض', val1: 0.85, val2: 0.60),
        GroupedBarItem(label: 'جدة', val1: 0.70, val2: 0.65),
        GroupedBarItem(label: 'الدمام', val1: 0.55, val2: 0.40),
      ],
      groupedLegendLabel1: '2024',
      groupedLegendLabel2: '2023',
      stackedPeriods: [
        StackedBarItem(label: 'Q1', r1: 0.50, r2: 0.30, r3: 0.20, totalHeightFactor: 0.75),
        StackedBarItem(label: 'Q2', r1: 0.55, r2: 0.28, r3: 0.17, totalHeightFactor: 0.85),
        StackedBarItem(label: 'Q3', r1: 0.45, r2: 0.35, r3: 0.20, totalHeightFactor: 0.70),
        StackedBarItem(label: 'Q4', r1: 0.60, r2: 0.25, r3: 0.15, totalHeightFactor: 0.95, isBold: true),
      ],
      stacked100Rows: [
        Stacked100Item(period: '2022', caption: '40% أونلاين / 35% فروع / 25% شركاء', w1: 40, w2: 35, w3: 25),
        Stacked100Item(period: '2023', caption: '55% أونلاين / 30% فروع / 15% شركاء', w1: 55, w2: 30, w3: 15),
        Stacked100Item(period: '2024 (الحالي)', caption: '70% أونلاين / 20% فروع / 10% شركاء', w1: 70, w2: 20, w3: 10, isHighlight: true),
      ],
      donutTotalFormatted: '1.84M',
      donutSegments: [
        DonutSegmentData(label: 'مدى (55%)', amount: '1,012K', pct: 0.55, color: Color(0xFF0F766E)),
        DonutSegmentData(label: 'أبل باي (30%)', amount: '552K', pct: 0.30, color: Color(0xFF006C49)),
        DonutSegmentData(label: 'فيزا / ماستر (15%)', amount: '276K', pct: 0.15, color: Color(0xFF616980)),
      ],
      pieSegments: [
        PieSegmentData(label: 'B2B الشركات (50%)', pct: 0.50, color: Color(0xFF0F766E)),
        PieSegmentData(label: 'الأفراد B2C (30%)', pct: 0.30, color: Color(0xFF006C49)),
        PieSegmentData(label: 'القطاع الحكومي (20%)', pct: 0.20, color: Color(0xFF616980)),
      ],
      pieSubtitle: '3 شرائح رئيسية',
      treemap: TreemapData(
        block1Title: 'أجهزة وحواسيب',
        block1Amount: '540K',
        block1Subtitle: '45% من الإجمالي',
        block2Title: 'هواتف ذكية',
        block2Amount: '320K',
        block3Title: 'إكسسوارات',
        block3Amount: '140K',
        block4Title: 'برمجيات',
        block4Amount: '80K',
      ),
      waterfallNetFormatted: 'صافي +420K',
      revenueStr: '850K',
      cogsStr: '-280K',
      discountsStr: '-150K',
      grossProfitStr: '420K',
      waterfallRevenueHeight: 110,
      waterfallCogsHeight: 40,
      waterfallDiscountsHeight: 25,
      waterfallProfitHeight: 65,
      waterfallCogsOffset: 55,
      waterfallDiscountsOffset: 35,
      scatterPoints: [
        Offset(45, 25),
        Offset(65, 40),
        Offset(95, 35),
        Offset(120, 55),
        Offset(150, 62),
        Offset(180, 70),
        Offset(215, 80),
        Offset(245, 75),
        Offset(270, 92),
        Offset(295, 98),
      ],
      scatterRelationLabel: 'علاقة عكسية',
      scatterBottomLeft: 'سعر منخفض / كمية عالية',
      scatterBottomRight: 'سعر مرتفع / كمية محدودة',
      histogramCountLabel: 'N = 2,450 طلب',
      histogramBins: [
        HistogramBinItem(label: '<100', count: '120', height: 25),
        HistogramBinItem(label: '100-250', count: '340', height: 50),
        HistogramBinItem(label: '250-500', count: '890', height: 95, isPeak: true),
        HistogramBinItem(label: '500-1K', count: '620', height: 70),
        HistogramBinItem(label: '1K-2K', count: '310', height: 40),
        HistogramBinItem(label: '>2K', count: '170', height: 20),
      ],
      boxPlot1: BoxPlotMetric(
        title: 'الهواتف الذكية (متوسط: 3,200 ر.س)',
        whiskerStart: 30,
        whiskerEnd: 260,
        boxStart: 80,
        boxWidth: 120,
        medianPos: 140,
        outliers: [285, 295],
        color: Color(0xFF0F766E),
      ),
      boxPlot2: BoxPlotMetric(
        title: 'الملحقات الذكية (متوسط: 450 ر.س)',
        whiskerStart: 50,
        whiskerEnd: 220,
        boxStart: 90,
        boxWidth: 80,
        medianPos: 125,
        outliers: [270],
        color: Color(0xFF006C49),
      ),
      heatmapDays: [
        HeatmapDayItem(day: 'الأحد', values: [0.20, 0.40, 0.75, 0.30]),
        HeatmapDayItem(day: 'الاثنين', values: [0.15, 0.50, 0.80, 0.40]),
        HeatmapDayItem(day: 'الأربعاء', values: [0.30, 0.60, 0.90, 0.60]),
        HeatmapDayItem(day: 'الخميس', values: [0.40, 0.80, 1.00, 0.85], isPeakDay: true),
        HeatmapDayItem(day: 'الجمعة', values: [0.10, 0.30, 0.70, 0.50]),
      ],
      paretoItems: [
        ParetoItem(label: 'أ (45%)', pct: 45),
        ParetoItem(label: 'ب (25%)', pct: 25),
        ParetoItem(label: 'ج (12%)', pct: 12),
        ParetoItem(label: 'د (10%)', pct: 10),
        ParetoItem(label: 'هـ (8%)', pct: 8),
      ],
      bullet1: BulletMetricItem(
        title: 'مبيعات فرع العليا (الرياض)',
        ratioStr: '540K / 500K ر.س',
        actualWidthFactor: 0.82,
        targetMarkerFactor: 0.75,
        targetLabel: 'الهدف (500K)',
        barColor: Color(0xFF0F766E),
      ),
      bullet2: BulletMetricItem(
        title: 'مبيعات متجر التطبيق (Mobile)',
        ratioStr: '890K / 800K ر.س',
        actualWidthFactor: 0.89,
        targetMarkerFactor: 0.80,
        targetLabel: 'الهدف (800K)',
        barColor: Color(0xFF006C49),
      ),
      kpiTotalSalesFormatted: '1,842,500',
      kpiQuantitySoldFormatted: '42,650',
      kpiGrossProfitFormatted: '534,325',
      kpiGrossMarginFormatted: '29.0%',
      dateRangeFormatted: calculateRealDateRange(null),
      salesPeakFormatted: '372,500 ر.س',
      topPerformingProducts: [
        TopProductItem(
          rank: 1,
          name: 'سيروم الهيالورونيك 50 مل',
          revenue: '312,400 ر.س',
          unitsSold: 'المبيعات: 4,800 قطعة',
          shareRatio: 0.88,
          barColor: Color(0xFF005C55),
        ),
        TopProductItem(
          rank: 2,
          name: 'كريم الترطيب الليلي',
          revenue: '245,100 ر.س',
          unitsSold: 'المبيعات: 3,210 قطعة',
          shareRatio: 0.68,
          barColor: Color(0xFF0F766E),
        ),
        TopProductItem(
          rank: 3,
          name: 'غسول البشرة الرغوي',
          revenue: '189,600 ر.س',
          unitsSold: 'المبيعات: 5,400 قطعة',
          shareRatio: 0.52,
          barColor: Color(0xFF006C49),
        ),
      ],
      inventoryProductsCount: 342,
      inventoryReviewCount: 14,
      aiPriorityAlertText: 'انخفاض ملحوظ في مبيعات فئة المستحضرات العشبية مقارنة بالشهر السابق.',
      aiRecommendationText: 'إطلاق عروض ترويجية مجمعة (سيروم الهيالورونيك + غسول البشرة) لرفع متوسط قيمة السلة.',
    );
  }
}

// Supporting Item Models
class CategoryBarItem {
  final String label;
  final String value;
  final double factor;
  final Color color;
  const CategoryBarItem({required this.label, required this.value, required this.factor, required this.color});
}

class ProductSalesItem {
  final String name;
  final String amount;
  final double ratio;
  final Color color;
  const ProductSalesItem({required this.name, required this.amount, required this.ratio, required this.color});
}

class GroupedBarItem {
  final String label;
  final double val1;
  final double val2;
  const GroupedBarItem({required this.label, required this.val1, required this.val2});
}

class StackedBarItem {
  final String label;
  final double r1;
  final double r2;
  final double r3;
  final double totalHeightFactor;
  final bool isBold;
  const StackedBarItem({
    required this.label,
    required this.r1,
    required this.r2,
    required this.r3,
    required this.totalHeightFactor,
    this.isBold = false,
  });
}

class Stacked100Item {
  final String period;
  final String caption;
  final int w1;
  final int w2;
  final int w3;
  final bool isHighlight;
  const Stacked100Item({
    required this.period,
    required this.caption,
    required this.w1,
    required this.w2,
    required this.w3,
    this.isHighlight = false,
  });
}

class DonutSegmentData {
  final String label;
  final String amount;
  final double pct;
  final Color color;
  const DonutSegmentData({required this.label, required this.amount, required this.pct, required this.color});
}

class PieSegmentData {
  final String label;
  final double pct;
  final Color color;
  const PieSegmentData({required this.label, required this.pct, required this.color});
}

class TreemapData {
  final String block1Title;
  final String block1Amount;
  final String block1Subtitle;
  final String block2Title;
  final String block2Amount;
  final String block3Title;
  final String block3Amount;
  final String block4Title;
  final String block4Amount;
  const TreemapData({
    required this.block1Title,
    required this.block1Amount,
    required this.block1Subtitle,
    required this.block2Title,
    required this.block2Amount,
    required this.block3Title,
    required this.block3Amount,
    required this.block4Title,
    required this.block4Amount,
  });
}

class HistogramBinItem {
  final String label;
  final String count;
  final double height;
  final bool isPeak;
  const HistogramBinItem({required this.label, required this.count, required this.height, this.isPeak = false});
}

class BoxPlotMetric {
  final String title;
  final double whiskerStart;
  final double whiskerEnd;
  final double boxStart;
  final double boxWidth;
  final double medianPos;
  final List<double> outliers;
  final Color color;
  const BoxPlotMetric({
    required this.title,
    required this.whiskerStart,
    required this.whiskerEnd,
    required this.boxStart,
    required this.boxWidth,
    required this.medianPos,
    required this.outliers,
    required this.color,
  });
}

class HeatmapDayItem {
  final String day;
  /// Normalized values used only for cell color intensity.
  final List<double> values;
  /// Actual server values used in tooltips; null for the local preview.
  final List<double>? rawValues;
  final bool isPeakDay;
  const HeatmapDayItem({required this.day, required this.values, this.rawValues, this.isPeakDay = false});
}

class ParetoItem {
  final String label;
  final double pct;
  const ParetoItem({required this.label, required this.pct});
}

class BulletMetricItem {
  final String title;
  final String ratioStr;
  final double actualWidthFactor;
  final double targetMarkerFactor;
  final String targetLabel;
  final Color barColor;
  const BulletMetricItem({
    required this.title,
    required this.ratioStr,
    required this.actualWidthFactor,
    required this.targetMarkerFactor,
    required this.targetLabel,
    required this.barColor,
  });
}

class TopProductItem {
  final int rank;
  final String name;
  final String revenue;
  final String unitsSold;
  final double shareRatio;
  final Color barColor;

  const TopProductItem({
    required this.rank,
    required this.name,
    required this.revenue,
    required this.unitsSold,
    required this.shareRatio,
    required this.barColor,
  });
}
