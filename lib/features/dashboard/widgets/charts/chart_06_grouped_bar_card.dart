import 'package:flutter/material.dart';
import '../../../analysis/models/dashboard_chart_data.dart';
import 'chart_card_shell.dart';

/// 06. أعمدة مجمعة - مقارنة الفترات (2023 مقابل 2024)
class Chart06GroupedBarCard extends StatefulWidget {
  final DashboardChartData data;
  final bool isDesktop;

  const Chart06GroupedBarCard({
    super.key,
    required this.data,
    this.isDesktop = false,
  });

  @override
  State<Chart06GroupedBarCard> createState() => _Chart06GroupedBarCardState();
}

class _Chart06GroupedBarCardState extends State<Chart06GroupedBarCard> {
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
    final activeItem = (_hoveredIdx != null && _hoveredIdx! < widget.data.groupedBranches.length)
        ? widget.data.groupedBranches[_hoveredIdx!]
        : null;

    return ChartCardShell(
      isDesktop: widget.isDesktop,
      numBadge: '06. أعمدة مجمعة',
      title: widget.data.backendChartTitle ?? 'مقارنة الفترات (2023 مقابل 2024)',
      subtitle: activeItem != null
          ? (widget.data.backendRawValues != null && widget.data.backendSecondaryValues != null && _hoveredIdx! < widget.data.backendRawValues!.length && _hoveredIdx! < widget.data.backendSecondaryValues!.length
              ? '${activeItem.label}: ${_backendSeriesLabel(0, '2023')} ${DashboardChartData.formatBackendValue(widget.data.backendRawValues![_hoveredIdx!], unit: widget.data.backendUnit)} • ${_backendSeriesLabel(1, '2024')} ${DashboardChartData.formatBackendValue(widget.data.backendSecondaryValues![_hoveredIdx!], unit: widget.data.backendUnit)}'
              : 'المحدد ${activeItem.label}: 2024 (${(activeItem.val2 * 100).toInt()}%) • 2023 (${(activeItem.val1 * 100).toInt()}%)')
          : (widget.data.backendChartDescription ?? 'مقارنة سنوية لأداء الفروع'),
      actionWidget: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(
              color: const Color(0xFF005B41),
              borderRadius: BorderRadius.circular(1.5),
            ),
          ),
          const SizedBox(width: 3),
          Text(
            _backendSeriesLabel(1, '2024'),
            style: const TextStyle(fontSize: 9, color: Color(0xFF64748B)),
          ),
          const SizedBox(width: 6),
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(
              color: const Color(0xFF94A3B8),
              borderRadius: BorderRadius.circular(1.5),
            ),
          ),
          const SizedBox(width: 3),
          Text(
            _backendSeriesLabel(0, '2023'),
            style: const TextStyle(fontSize: 9, color: Color(0xFF64748B)),
          ),
        ],
      ),
      child: SizedBox(
        height: ChartCardInteractionScope.isExpandedOf(context) ? 300 : 170,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: List.generate(widget.data.groupedBranches.length, (i) {
            final item = widget.data.groupedBranches[i];
            final isHovered = (_hoveredIdx == i);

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
                      transform: Matrix4.translationValues(0, isHovered ? -5 : 0, 0),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Container(
                            width: isHovered ? 16 : 14,
                            height: (ChartCardInteractionScope.isExpandedOf(context) ? 210 : 80) * item.val1,
                            decoration: BoxDecoration(
                              color: isHovered ? const Color(0xFF94A3B8) : const Color(0xFFCBD5E1),
                              borderRadius: const BorderRadius.vertical(top: Radius.circular(3)),
                              boxShadow: isHovered
                                  ? [
                                      BoxShadow(
                                        color: Colors.black.withValues(alpha: 0.15),
                                        blurRadius: 4,
                                        offset: const Offset(0, 2),
                                      )
                                    ]
                                  : null,
                            ),
                          ),
                          const SizedBox(width: 3),
                          Container(
                            width: isHovered ? 16 : 14,
                            height: (ChartCardInteractionScope.isExpandedOf(context) ? 210 : 80) * item.val2,
                            decoration: BoxDecoration(
                              color: isHovered ? const Color(0xFF007A56) : const Color(0xFF005B41),
                              borderRadius: const BorderRadius.vertical(top: Radius.circular(3)),
                              boxShadow: isHovered
                                  ? [
                                      BoxShadow(
                                        color: const Color(0xFF005B41).withValues(alpha: 0.35),
                                        blurRadius: 6,
                                        offset: const Offset(0, 2),
                                      )
                                    ]
                                  : null,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 6),
                    AnimatedDefaultTextStyle(
                      duration: const Duration(milliseconds: 150),
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: isHovered ? FontWeight.bold : FontWeight.normal,
                        color: isHovered ? const Color(0xFF005B41) : const Color(0xFF64748B),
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
