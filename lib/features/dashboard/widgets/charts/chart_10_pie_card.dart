import 'package:flutter/material.dart';

import '../../../analysis/models/dashboard_chart_data.dart';
import '../dashboard_chart_painters.dart';
import 'chart_card_shell.dart';

/// 10. رسم بياني دائري - يعرض جميع الفئات الموجودة في بيانات التحليل.
class Chart10PieCard extends StatefulWidget {
  final DashboardChartData data;
  final bool isDesktop;

  const Chart10PieCard({
    super.key,
    required this.data,
    this.isDesktop = false,
  });

  @override
  State<Chart10PieCard> createState() => _Chart10PieCardState();
}

class _Chart10PieCardState extends State<Chart10PieCard> {
  int? _hoveredIndex;

  @override
  Widget build(BuildContext context) {
    final segments = widget.data.pieSegments;
    final activeSlice = (_hoveredIndex != null && _hoveredIndex! < segments.length)
        ? segments[_hoveredIndex!]
        : null;
    final isExpanded = ChartCardInteractionScope.isExpandedOf(context);
    final isNarrowDetail = isExpanded && MediaQuery.sizeOf(context).width < 700;
    final chartSize = isExpanded
        ? (MediaQuery.sizeOf(context).width < 480 ? 190.0 : 270.0)
        : 140.0;

    final chart = SizedBox(
      width: chartSize,
      height: chartSize,
      child: CustomPaint(
        size: Size(chartSize, chartSize),
        painter: PieChartPainter(
          segments: segments,
          hoveredIdx: _hoveredIndex,
        ),
      ),
    );

    final legend = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: List.generate(segments.length, (idx) {
        final segment = segments[idx];
        final isHovered = _hoveredIndex == idx;
        return MouseRegion(
          cursor: SystemMouseCursors.click,
          onEnter: (_) => setState(() => _hoveredIndex = idx),
          onExit: (_) => setState(() => _hoveredIndex = null),
          child: InkWell(
            onTap: () => setState(() => _hoveredIndex = isHovered ? null : idx),
            borderRadius: BorderRadius.circular(6),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              padding: EdgeInsets.symmetric(
                horizontal: 7,
                vertical: isExpanded ? 7 : 4,
              ),
              margin: const EdgeInsets.only(bottom: 2),
              decoration: BoxDecoration(
                color: isHovered ? const Color(0xFFF1F5F9) : Colors.transparent,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Row(
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    width: isHovered ? 12 : 10,
                    height: isHovered ? 12 : 10,
                    decoration: BoxDecoration(
                      color: segment.color,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      segment.label,
                      maxLines: isExpanded ? 2 : 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: isExpanded ? 13 : 10,
                        fontWeight: isHovered ? FontWeight.bold : FontWeight.normal,
                        color: isHovered
                            ? const Color(0xFF0F172A)
                            : const Color(0xFF334155),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '${(segment.pct * 100).toStringAsFixed(1)}%',
                    style: TextStyle(
                      fontSize: isExpanded ? 13 : 10,
                      fontWeight: FontWeight.bold,
                      color: isHovered ? segment.color : const Color(0xFF0F172A),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }),
    );

    final legendScroll = ConstrainedBox(
      constraints: BoxConstraints(maxHeight: isExpanded ? 480 : 180),
      child: SingleChildScrollView(child: legend),
    );

    return ChartCardShell(
      isDesktop: widget.isDesktop,
      numBadge: '10. رسم بياني دائري',
      title: widget.data.backendChartTitle ?? 'توزيع القيم حسب الفئة',
      subtitle: activeSlice != null
          ? 'المحدد: ${activeSlice.label} — ${(activeSlice.pct * 100).toStringAsFixed(1)}%'
          : (widget.data.backendChartDescription ?? widget.data.pieSubtitle),
      child: isNarrowDetail
          ? Column(
              children: [
                Center(child: chart),
                const SizedBox(height: 14),
                SizedBox(width: double.infinity, child: legendScroll),
              ],
            )
          : Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                chart,
                const SizedBox(width: 16),
                Expanded(child: legendScroll),
              ],
            ),
    );
  }
}
