import 'package:flutter/material.dart';
import '../../../analysis/models/dashboard_chart_data.dart';
import '../dashboard_chart_painters.dart';
import 'chart_card_shell.dart';

/// 15. الصندوق والطرفين (Box Plot) - توزيع الأسعار وانكشاف القنوات
class Chart15BoxPlotCard extends StatefulWidget {
  final DashboardChartData data;
  final bool isDesktop;

  const Chart15BoxPlotCard({
    super.key,
    required this.data,
    this.isDesktop = false,
  });

  @override
  State<Chart15BoxPlotCard> createState() => _Chart15BoxPlotCardState();
}

class _Chart15BoxPlotCardState extends State<Chart15BoxPlotCard> {
  int? _hoveredBox;

  Widget _buildBoxRow(int idx, BoxPlotMetric item) {
    final isHovered = (_hoveredBox == idx);

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hoveredBox = idx),
      onExit: (_) => setState(() => _hoveredBox = null),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        decoration: BoxDecoration(
          color: isHovered ? const Color(0xFFF0FDF4) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isHovered
                ? const Color(0xFF005B41).withValues(alpha: 0.35)
                : Colors.transparent,
            width: 1,
          ),
          boxShadow: isHovered
              ? [
                  BoxShadow(
                    color: const Color(0xFF005B41).withValues(alpha: 0.06),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  )
                ]
              : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                SizedBox(
                  width: ChartCardInteractionScope.isExpandedOf(context) ? 220 : 90,
                  child: AnimatedDefaultTextStyle(
                    duration: const Duration(milliseconds: 150),
                    style: TextStyle(
                      fontSize: 9,
                      fontWeight:
                          isHovered ? FontWeight.w900 : FontWeight.bold,
                      color: isHovered
                          ? const Color(0xFF005B41)
                          : const Color(0xFF0F172A),
                    ),
                    child: Text(
                      item.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                Expanded(
                  child: SizedBox(
                    height: ChartCardInteractionScope.isExpandedOf(context) ? 100 : 36,
                    child: CustomPaint(
                      painter: BoxPlotPainter(
                        whiskerStart: item.whiskerStart,
                        whiskerEnd: item.whiskerEnd,
                        boxStart: item.boxStart,
                        boxWidth: item.boxWidth,
                        medianPos: item.medianPos,
                        outliers: item.outliers,
                        boxColor: isHovered
                            ? const Color(0xFF005B41)
                            : item.color,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            if (isHovered) ...[
              const SizedBox(height: 2),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  widget.data.backendRawValues != null && widget.data.backendRawValues!.length >= 5
                  ? 'الوسيط: ${DashboardChartData.formatBackendValue(widget.data.backendRawValues![2], unit: widget.data.backendUnit)} • الربيعان: ${DashboardChartData.formatBackendValue(widget.data.backendRawValues![1], unit: widget.data.backendUnit)} - ${DashboardChartData.formatBackendValue(widget.data.backendRawValues![3], unit: widget.data.backendUnit)}'
                  : 'الوسيط: ${(item.medianPos * 300).round()} ر.س • المدى الربيعي: ${(item.boxStart * 300).round()} - ${((item.boxStart + item.boxWidth) * 300).round()} ر.س',
                  style: const TextStyle(
                    fontSize: 8,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF065F46),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ChartCardShell(
      isDesktop: widget.isDesktop,
      numBadge: '15. الصندوق والطرفين',
      title: widget.data.backendChartTitle ?? 'توزيع الأسعار وانكشاف القنوات',
      child: Column(
        children: [
          _buildBoxRow(1, widget.data.boxPlot1),
          if (widget.data.backendRawValues == null) ...[
            const SizedBox(height: 6),
            _buildBoxRow(2, widget.data.boxPlot2),
          ],
        ],
      ),
    );
  }
}
