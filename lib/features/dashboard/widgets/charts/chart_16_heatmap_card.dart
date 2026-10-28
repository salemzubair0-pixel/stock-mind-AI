import 'package:flutter/material.dart';
import '../../../analysis/models/dashboard_chart_data.dart';
import 'chart_card_shell.dart';

/// 16. الخريطة الحرارية - خريطة المبيعات بحسب اليوم والساعة
/// تفاعلي: عند التمرير بالماوس فوق أي خلية زمنية تبرز الخلية ويظهر توقيت الذروة وكثافة المبيعات
class Chart16HeatmapCard extends StatefulWidget {
  final DashboardChartData data;
  final bool isDesktop;

  const Chart16HeatmapCard({
    super.key,
    required this.data,
    this.isDesktop = false,
  });

  @override
  State<Chart16HeatmapCard> createState() => _Chart16HeatmapCardState();
}

class _Chart16HeatmapCardState extends State<Chart16HeatmapCard> {
  String? _hoveredInfo;

  @override
  Widget build(BuildContext context) {
    return ChartCardShell(
      isDesktop: widget.isDesktop,
      numBadge: '16. الخريطة الحرارية',
      title: widget.data.backendChartTitle ?? 'خريطة المبيعات بحسب اليوم والساعة',
      subtitle: _hoveredInfo ?? widget.data.backendChartDescription,
      child: Column(
        children: [
          for (final day in widget.data.heatmapDays) ...[
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                children: [
                  SizedBox(
                    width: ChartCardInteractionScope.isExpandedOf(context) ? 76 : 44,
                    child: Text(
                      day.day,
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: day.isPeakDay
                            ? FontWeight.bold
                            : FontWeight.normal,
                        color: day.isPeakDay
                            ? const Color(0xFF005B41)
                            : const Color(0xFF64748B),
                      ),
                    ),
                  ),
                  for (int hIdx = 0; hIdx < day.values.length; hIdx++) ...[
                    _buildHeatmapCell(
                      day.day,
                      hIdx,
                      day.values[hIdx],
                      rawValue: day.rawValues != null && hIdx < day.rawValues!.length ? day.rawValues![hIdx] : null,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildHeatmapCell(String dayName, int hourIdx, double val, {double? rawValue}) {
    final seriesLabels = widget.data.backendSeriesLabels;
    final cellLabel = seriesLabels != null && hourIdx < seriesLabels.length
        ? seriesLabels[hourIdx]
        : 'الفترة ${hourIdx + 1}';
    final cellValue = rawValue == null
        ? 'كثافة ${(val * 100).toInt()}%'
        : DashboardChartData.formatBackendValue(rawValue, unit: widget.data.backendUnit);
    return Expanded(
      child: Tooltip(
        message: rawValue == null ? '$dayName ($cellLabel): $cellValue' : '$dayName - $cellLabel: $cellValue',
        waitDuration: const Duration(milliseconds: 100),
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          onEnter: (_) {
            setState(() {
              _hoveredInfo = rawValue == null
                  ? '$dayName - $cellLabel: كثافة ${(val * 100).toInt()}%'
                  : '$dayName - $cellLabel: ${DashboardChartData.formatBackendValue(rawValue, unit: widget.data.backendUnit)}';
            });
          },
          onExit: (_) {
            setState(() => _hoveredInfo = null);
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            height: ChartCardInteractionScope.isExpandedOf(context) ? 36 : 18,
            margin: const EdgeInsets.symmetric(horizontal: 2),
            decoration: BoxDecoration(
              color: const Color(0xFF005B41)
                  .withValues(alpha: val.clamp(0.12, 1.0)),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
      ),
    );
  }
}
