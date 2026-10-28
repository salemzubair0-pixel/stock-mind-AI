import 'package:flutter/material.dart';
import '../../../analysis/models/dashboard_chart_data.dart';
import 'chart_card_shell.dart';

/// 07. أعمدة مكدسة - مكونات المبيعات حسب الربع السنوي
class Chart07StackedBarCard extends StatefulWidget {
  final DashboardChartData data;
  final bool isDesktop;

  const Chart07StackedBarCard({
    super.key,
    required this.data,
    this.isDesktop = false,
  });

  @override
  State<Chart07StackedBarCard> createState() => _Chart07StackedBarCardState();
}

class _Chart07StackedBarCardState extends State<Chart07StackedBarCard> {
  int? _hoveredIdx;

  String _backendSeriesLabel(int index, String fallback) {
    final labels = widget.data.backendSeriesLabels;
    if (labels == null || index < 0 || index >= labels.length || labels[index].isEmpty) {
      if (widget.data.backendRawValues != null) return 'السلسلة ${index + 1}';
      return fallback;
    }
    return labels[index];
  }

  @override
  Widget build(BuildContext context) {
    final activeItem = (_hoveredIdx != null &&
            _hoveredIdx! < widget.data.stackedPeriods.length)
        ? widget.data.stackedPeriods[_hoveredIdx!]
        : null;

    return ChartCardShell(
      isDesktop: widget.isDesktop,
      numBadge: '07. أعمدة مكدسة',
      title: widget.data.backendChartTitle ?? 'مكونات المبيعات حسب الربع السنوي',
      subtitle: activeItem != null
          ? 'المحدد ${activeItem.label}: ${_backendSeriesLabel(0, 'السلسلة 1')} ${(activeItem.r1 * 100).toInt()}% • ${_backendSeriesLabel(1, 'السلسلة 2')} ${(activeItem.r2 * 100).toInt()}%${widget.data.backendSeriesLabels != null && widget.data.backendSeriesLabels!.length > 2 ? ' • ${widget.data.backendSeriesLabels![2]} ${(activeItem.r3 * 100).toInt()}%' : ''}'
          : (widget.data.backendChartDescription ?? 'توزيع قنوات البيع حسب الربع'),
      actionWidget: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (widget.data.backendRawValues == null || (widget.data.backendSeriesLabels?.length ?? 0) > 2) ...[
            Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(
                color: const Color(0xFF005B41),
                borderRadius: BorderRadius.circular(1.5),
              ),
            ),
            const SizedBox(width: 3),
            Text(_backendSeriesLabel(2, 'مباشر'),
                style: const TextStyle(fontSize: 8.5, color: Color(0xFF64748B))),
            const SizedBox(width: 5),
          ],
          if (widget.data.backendRawValues == null || (widget.data.backendSeriesLabels?.length ?? 0) > 1) ...[
            Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(
                color: const Color(0xFF0D9488),
                borderRadius: BorderRadius.circular(1.5),
              ),
            ),
            const SizedBox(width: 3),
            Text(_backendSeriesLabel(1, 'إلكتروني'),
                style: const TextStyle(fontSize: 8.5, color: Color(0xFF64748B))),
            const SizedBox(width: 5),
          ],
          if (widget.data.backendRawValues == null || (widget.data.backendSeriesLabels?.isNotEmpty ?? false)) ...[
            Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(
                color: const Color(0xFF64748B),
                borderRadius: BorderRadius.circular(1.5),
              ),
            ),
            const SizedBox(width: 3),
            Text(_backendSeriesLabel(0, 'جملة'),
                style: const TextStyle(fontSize: 8.5, color: Color(0xFF64748B))),
          ],
        ],
      ),
      child: SizedBox(
        height: ChartCardInteractionScope.isExpandedOf(context) ? 300 : 170,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: List.generate(widget.data.stackedPeriods.length, (i) {
            final item = widget.data.stackedPeriods[i];
            final isHovered = (_hoveredIdx == i);
            final totalH = (ChartCardInteractionScope.isExpandedOf(context) ? 210 : 80) * item.totalHeightFactor;

            return Flexible(
              child: MouseRegion(
                cursor: SystemMouseCursors.click,
                onEnter: (_) => setState(() => _hoveredIdx = i),
                onExit: (_) => setState(() => _hoveredIdx = null),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      curve: Curves.easeOutCubic,
                      transform:
                          Matrix4.translationValues(0, isHovered ? -5 : 0, 0),
                      width: isHovered ? 26 : 22,
                      height: totalH,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(4),
                        boxShadow: isHovered
                            ? [
                                BoxShadow(
                                  color: const Color(0xFF005B41)
                                      .withValues(alpha: 0.3),
                                  blurRadius: 8,
                                  offset: const Offset(0, 3),
                                )
                              ]
                            : null,
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        children: [
                          if (item.r1 > 0) Expanded(
                            flex: (item.r1 * 100).round().clamp(1, 100),
                            child: Container(color: isHovered ? const Color(0xFF475569) : const Color(0xFF64748B)),
                          ),
                          if (item.r2 > 0) Expanded(
                            flex: (item.r2 * 100).round().clamp(1, 100),
                            child: Container(color: isHovered ? const Color(0xFF14B8A6) : const Color(0xFF0D9488)),
                          ),
                          if (item.r3 > 0) Expanded(
                            flex: (item.r3 * 100).round().clamp(1, 100),
                            child: Container(color: isHovered ? const Color(0xFF007A56) : const Color(0xFF005B41)),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 6),
                    AnimatedDefaultTextStyle(
                      duration: const Duration(milliseconds: 150),
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight:
                            isHovered ? FontWeight.bold : FontWeight.normal,
                        color: isHovered
                            ? const Color(0xFF005B41)
                            : const Color(0xFF64748B),
                      ),
                      child: Text(
                        item.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}
