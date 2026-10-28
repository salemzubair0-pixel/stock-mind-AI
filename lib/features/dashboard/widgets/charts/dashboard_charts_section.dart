import 'package:flutter/material.dart';

import '../../../analysis/models/dashboard_chart_data.dart';
import 'backend_chart_spec.dart';
import 'chart_card_shell.dart';
import 'chart_01_line_card.dart';
import 'chart_02_area_card.dart';
import 'chart_03_combo_card.dart';
import 'chart_04_vertical_bar_card.dart';
import 'chart_05_horizontal_bar_card.dart';
import 'chart_06_grouped_bar_card.dart';
import 'chart_07_stacked_bar_card.dart';
import 'chart_08_stacked_100_card.dart';
import 'chart_09_donut_card.dart';
import 'chart_10_pie_card.dart';
import 'chart_12_waterfall_card.dart';
import 'chart_14_histogram_card.dart';
import 'chart_17_pareto_card.dart';
import 'chart_18_bullet_card.dart';

/// Displays only the chart instances supported by the current analysis result.
/// Desktop uses two cards per row; compact layouts use one. A chart opens in a
/// dedicated detail view without changing the underlying analysis payload.
class DashboardChartsSection extends StatelessWidget {
  final DashboardChartData data;
  final bool isDesktop;
  final BackendDashboardData? backendDashboard;

  const DashboardChartsSection({
    super.key,
    required this.data,
    this.isDesktop = false,
    this.backendDashboard,
  });

  @override
  Widget build(BuildContext context) {
    final dashboard = backendDashboard;
    final charts = dashboard?.charts ?? const <BackendChartSpec>[];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildSectionHeader(charts.length),
        const SizedBox(height: 16),
        if (dashboard == null)
          _buildEmptyState(
            'لم تصل بيانات الرسوم من الخادم. لن نعرض رسومًا تجريبية بدل نتائج التحليل الفعلية.',
          )
        else if (charts.isEmpty)
          _buildEmptyState(dashboard.emptyMessage)
        else
          _buildBackendChartGrid(charts),
      ],
    );
  }

  Widget _buildSectionHeader(int chartCount) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? 20 : 16,
        vertical: isDesktop ? 16 : 14,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.025),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: const Color(0xFFE8F4F2),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.auto_awesome_mosaic_rounded,
              color: Color(0xFF0F766E),
              size: 23,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'أشكال ورسوم التحليل النهائي',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: isDesktop ? 17 : 15,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'رسوم مبنية على البيانات التي أمكن تحليلها من الملف',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
            decoration: BoxDecoration(
              color: const Color(0xFFE8F4F2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '$chartCount رسم',
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: Color(0xFF0F766E),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(String message) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.insert_chart_outlined_rounded,
              size: 38, color: Color(0xFF94A3B8)),
          const SizedBox(height: 10),
          Text(
            message.isNotEmpty
                ? message
                : 'لم تتوفر بيانات كافية لإنشاء رسوم موثوقة لهذا الملف.',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 13,
              height: 1.5,
              color: Color(0xFF64748B),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBackendChartGrid(List<BackendChartSpec> charts) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final useTwoColumns = isDesktop && constraints.maxWidth >= 760;
        const gap = 18.0;
        final itemWidth = useTwoColumns
            ? (constraints.maxWidth - gap) / 2
            : constraints.maxWidth;

        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: charts.map((chart) {
            return SizedBox(
              width: itemWidth,
              child: ChartCardInteractionScope(
                onTap: () => _openChartDetails(context, chart),
                child: _buildBackendChartCard(
                  chart,
                  data.fileName,
                  isDesktop: isDesktop,
                ),
              ),
            );
          }).toList(growable: false),
        );
      },
    );
  }

  void _openChartDetails(BuildContext context, BackendChartSpec chart) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => _ChartDetailsPage(
          chart: chart,
          fileName: data.fileName,
        ),
      ),
    );
  }
}

class _ChartDetailsPage extends StatelessWidget {
  final BackendChartSpec chart;
  final String fileName;

  const _ChartDetailsPage({required this.chart, required this.fileName});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        appBar: AppBar(
          backgroundColor: Colors.white,
          foregroundColor: const Color(0xFF0F172A),
          elevation: 0,
          title: Text(
            chart.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
          ),
          bottom: const PreferredSize(
            preferredSize: Size.fromHeight(1),
            child: Divider(height: 1, color: Color(0xFFE2E8F0)),
          ),
        ),
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final maxWidth = constraints.maxWidth >= 1200
                  ? 1120.0
                  : constraints.maxWidth;
              return SingleChildScrollView(
                padding: EdgeInsets.all(constraints.maxWidth >= 700 ? 24 : 12),
                child: Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: maxWidth),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ChartCardInteractionScope(
                          isExpanded: true,
                          child: _buildBackendChartCard(
                            chart,
                            fileName,
                            isDesktop: constraints.maxWidth >= 700,
                          ),
                        ),
                        const SizedBox(height: 18),
                        _buildChartValuesTable(chart),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

Widget _buildChartValuesTable(BackendChartSpec chart) {
  final series = chart.series.where((item) => item['values'] is List).toList(growable: false);
  final columns = <DataColumn>[
    const DataColumn(label: Text('الفئة / الفترة')),
    if (chart.xValues != null) const DataColumn(label: Text('قيمة X')),
    DataColumn(label: Text(chart.valueLabel.isNotEmpty ? chart.valueLabel : 'القيمة')),
    ...series.asMap().entries.map((entry) {
      final item = entry.value;
      final name = item['label'] ?? item['name'] ?? item['title'] ?? item['id'];
      return DataColumn(label: Text(name?.toString().isNotEmpty == true ? name.toString() : 'السلسلة ${entry.key + 1}'));
    }),
  ];

  String formatValue(Object? value) {
    if (value is num) {
      return DashboardChartData.formatBackendValue(value.toDouble(), unit: chart.unit);
    }
    return 'غير متاح';
  }

  final rows = <DataRow>[];
  for (var index = 0; index < chart.labels.length; index++) {
    rows.add(DataRow(cells: [
      DataCell(Text(chart.labels[index])),
      if (chart.xValues != null)
        DataCell(Text(formatValue(index < chart.xValues!.length ? chart.xValues![index] : null))),
      DataCell(Text(formatValue(index < chart.values.length ? chart.values[index] : null))),
      ...series.map((item) {
        final values = item['values'] as List;
        return DataCell(Text(formatValue(index < values.length ? values[index] : null)));
      }),
    ]));
  }

  return Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: const Color(0xFFE2E8F0)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'القيم المستخدمة في الرسم',
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: Color(0xFF0F172A)),
        ),
        const SizedBox(height: 10),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            headingRowColor: WidgetStateProperty.all(const Color(0xFFF1F5F9)),
            columns: columns,
            rows: rows,
          ),
        ),
      ],
    ),
  );
}

Widget _buildBackendChartCard(
  BackendChartSpec chart,
  String fileName, {
  required bool isDesktop,
}) {
  final chartData = DashboardChartData.fromBackendChart(
    chart.toJson(),
    fileName: fileName,
  );
  switch (chart.chartType) {
    case 'line':
      return Chart01LineCard(data: chartData, isDesktop: isDesktop);
    case 'area':
      return Chart02AreaCard(data: chartData, isDesktop: isDesktop);
    case 'combo':
      return Chart03ComboCard(data: chartData, isDesktop: isDesktop);
    case 'vertical_bar':
    case 'bar':
      return Chart04VerticalBarCard(data: chartData, isDesktop: isDesktop);
    case 'horizontal_bar':
      return Chart05HorizontalBarCard(data: chartData, isDesktop: isDesktop);
    case 'grouped_bar':
      return Chart06GroupedBarCard(data: chartData, isDesktop: isDesktop);
    case 'stacked_bar':
      return Chart07StackedBarCard(data: chartData, isDesktop: isDesktop);
    case 'stacked_100':
      return Chart08Stacked100Card(data: chartData, isDesktop: isDesktop);
    case 'donut':
      return Chart09DonutCard(data: chartData, isDesktop: isDesktop);
    case 'pie':
      return Chart10PieCard(data: chartData, isDesktop: isDesktop);
    case 'waterfall':
      return Chart12WaterfallCard(data: chartData, isDesktop: isDesktop);
    case 'histogram':
      return Chart14HistogramCard(data: chartData, isDesktop: isDesktop);
    case 'pareto':
      return Chart17ParetoCard(data: chartData, isDesktop: isDesktop);
    case 'bullet':
      return Chart18BulletCard(data: chartData, isDesktop: isDesktop);
    default:
      return const SizedBox.shrink();
  }
}
