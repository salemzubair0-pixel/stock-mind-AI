import 'package:flutter/material.dart';
import '../../../analysis/models/dashboard_chart_data.dart';
import 'chart_card_shell.dart';

/// 08. مكدس نسبي 100% - نسب الحصة لفئات المنتجات
class Chart08Stacked100Card extends StatefulWidget {
  final DashboardChartData data;
  final bool isDesktop;

  const Chart08Stacked100Card({
    super.key,
    required this.data,
    this.isDesktop = false,
  });

  @override
  State<Chart08Stacked100Card> createState() => _Chart08Stacked100CardState();
}

class _Chart08Stacked100CardState extends State<Chart08Stacked100Card> {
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
    return ChartCardShell(
      isDesktop: widget.isDesktop,
      numBadge: '08. مكدس نسبي 100%',
      title: widget.data.backendChartTitle ?? 'نسب الحصة لفئات المنتجات',
      subtitle: widget.data.backendChartDescription ?? 'توزيع الحصص النسبية لكل فئة',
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
            Text(_backendSeriesLabel(2, 'عناية'),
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
            Text(_backendSeriesLabel(1, 'مستحضرات'),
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
            Text(_backendSeriesLabel(0, 'أخرى'),
                style: const TextStyle(fontSize: 8.5, color: Color(0xFF64748B))),
          ],
        ],
      ),
      child: Column(
        children: List.generate(widget.data.stacked100Rows.length, (i) {
          final row = widget.data.stacked100Rows[i];
          final isHovered = (_hoveredIdx == i);

          return MouseRegion(
            cursor: SystemMouseCursors.click,
            onEnter: (_) => setState(() => _hoveredIdx = i),
            onExit: (_) => setState(() => _hoveredIdx = null),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              curve: Curves.easeOutCubic,
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              decoration: BoxDecoration(
                color: isHovered
                    ? const Color(0xFFF0FDF4)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: isHovered
                      ? const Color(0xFF005B41).withValues(alpha: 0.3)
                      : Colors.transparent,
                  width: 1,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      AnimatedDefaultTextStyle(
                        duration: const Duration(milliseconds: 150),
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: isHovered
                              ? const Color(0xFF005B41)
                              : const Color(0xFF0F172A),
                        ),
                        child: Text(row.period),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          isHovered
                              ? '${widget.data.backendSeriesLabels?.elementAt(0) ?? 'أخرى'}: ${row.w1}% • ${_backendSeriesLabel(1, 'مستحضرات')}: ${row.w2}%${widget.data.backendSeriesLabels != null && widget.data.backendSeriesLabels!.length > 2 ? ' • ${widget.data.backendSeriesLabels![2]}: ${row.w3}%' : ''}'
                              : row.caption,
                          textAlign: TextAlign.end,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight: isHovered
                                ? FontWeight.bold
                                : FontWeight.normal,
                            color: isHovered
                                ? const Color(0xFF065F46)
                                : const Color(0xFF64748B),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      height: isHovered ? 14 : 11,
                      child: Row(
                        children: [
                          if (row.w1 > 0) Expanded(
                            flex: row.w1.clamp(1, 100),
                            child: Container(color: isHovered ? const Color(0xFF475569) : const Color(0xFF64748B)),
                          ),
                          if (row.w2 > 0) Expanded(
                            flex: row.w2.clamp(1, 100),
                            child: Container(color: isHovered ? const Color(0xFF14B8A6) : const Color(0xFF0D9488)),
                          ),
                          if (row.w3 > 0) Expanded(
                            flex: row.w3.clamp(1, 100),
                            child: Container(color: isHovered ? const Color(0xFF007A56) : const Color(0xFF005B41)),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}
