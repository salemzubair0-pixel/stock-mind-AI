import 'package:flutter/material.dart';

import '../../../analysis/models/dashboard_chart_data.dart';
import '../dashboard_chart_painters.dart';
import 'chart_card_shell.dart';

/// 09. رسم بياني حلقي - عرض ديناميكي لجميع الفئات المتاحة من الخادم.
class Chart09DonutCard extends StatefulWidget {
  final DashboardChartData data;
  final bool isDesktop;

  const Chart09DonutCard({
    super.key,
    required this.data,
    this.isDesktop = false,
  });

  @override
  State<Chart09DonutCard> createState() => _Chart09DonutCardState();
}

class _Chart09DonutCardState extends State<Chart09DonutCard> {
  int? _hoveredIndex;

  @override
  Widget build(BuildContext context) {
    final segments = widget.data.donutSegments;
    final activeSeg = (_hoveredIndex != null && _hoveredIndex! < segments.length)
        ? segments[_hoveredIndex!]
        : null;
    final isExpanded = ChartCardInteractionScope.isExpandedOf(context);
    final isNarrowDetail = isExpanded && MediaQuery.sizeOf(context).width < 700;
    final chartSize = isExpanded
        ? (MediaQuery.sizeOf(context).width < 480 ? 190.0 : 270.0)
        : 150.0;

    final centerTitle = activeSeg != null
        ? '${(activeSeg.pct * 100).toStringAsFixed(0)}%'
        : widget.data.donutTotalFormatted;
    final centerSubtitle = activeSeg?.label ?? 'الإجمالي';

    final chart = SizedBox(
      width: chartSize,
      height: chartSize,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: Size(chartSize, chartSize),
            painter: DonutChartPainter(
              segments: segments,
              hoveredIdx: _hoveredIndex,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: AnimatedDefaultTextStyle(
                    duration: const Duration(milliseconds: 180),
                    style: TextStyle(
                      fontSize: isExpanded ? 22 : (activeSeg != null ? 14 : 12),
                      fontWeight: FontWeight.w900,
                      color: activeSeg?.color ?? const Color(0xFF0F172A),
                    ),
                    child: Text(centerTitle),
                  ),
                ),
                AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 180),
                  style: TextStyle(
                    fontSize: isExpanded ? 13 : (activeSeg != null ? 9 : 8),
                    fontWeight: activeSeg != null ? FontWeight.bold : FontWeight.normal,
                    color: activeSeg != null
                        ? const Color(0xFF0F172A)
                        : const Color(0xFF64748B),
                  ),
                  child: Text(
                    centerSubtitle,
                    maxLines: 2,
                    textAlign: TextAlign.center,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ],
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
                    width: isHovered ? 11 : 9,
                    height: isHovered ? 11 : 9,
                    decoration: BoxDecoration(
                      color: segment.color,
                      shape: BoxShape.circle,
                      boxShadow: isHovered
                          ? [
                              BoxShadow(
                                color: segment.color.withValues(alpha: 0.3),
                                blurRadius: 4,
                              ),
                            ]
                          : null,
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
      numBadge: '09. رسم بياني حلقي',
      title: widget.data.backendChartTitle ?? 'توزيع القيم حسب الفئة',
      subtitle: activeSeg != null
          ? 'تحديد: ${activeSeg.label} — ${(activeSeg.pct * 100).toStringAsFixed(1)}%'
          : widget.data.backendChartDescription,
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
