import 'package:flutter/material.dart';
import '../../../analysis/models/dashboard_chart_data.dart';
import '../dashboard_chart_painters.dart';
import 'chart_card_shell.dart';

/// 01. رسم بياني خطي - اتجاه المبيعات عبر الأيام
/// تفاعلي بالكامل: عند التمرير بالماوس أو اللمس يتم تعقب النقطة وعرض القيمة الدقيقة ومسارها
class Chart01LineCard extends StatefulWidget {
  final DashboardChartData data;
  final bool isDesktop;

  const Chart01LineCard({
    super.key,
    required this.data,
    this.isDesktop = false,
  });

  @override
  State<Chart01LineCard> createState() => _Chart01LineCardState();
}

class _Chart01LineCardState extends State<Chart01LineCard> {
  int? _hoverIdx;

  String? _getTooltipForIndex(int idx) {
    if (idx < 0 || idx >= widget.data.lineXLabels.length) return null;
    final label = widget.data.lineXLabels[idx];
    final rawValues = widget.data.backendRawValues;
    if (rawValues != null && idx < rawValues.length) {
      final value = DashboardChartData.formatBackendValue(rawValues[idx], unit: widget.data.backendUnit);
      return '$label: $value';
    }
    if (idx == widget.data.peakIndex) {
      return widget.data.peakTooltipText;
    }
    final estimatedVal =
        (widget.data.linePoints[idx] * (widget.data.totalRevenue > 0 ? widget.data.totalRevenue * 0.35 : 372500)).toInt();
    final formatted = estimatedVal.toString().replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]},',
        );
    return '$label: $formatted ر.س';
  }

  void _updateHover(Offset localPos, double width) {
    final count = widget.data.linePoints.length;
    if (count <= 1 || width <= 0) return;
    final slotW = width / (count - 1);
    final idx = (localPos.dx / slotW).round().clamp(0, count - 1);
    if (_hoverIdx != idx) {
      setState(() => _hoverIdx = idx);
    }
  }

  @override
  Widget build(BuildContext context) {
    final activeLabel = _hoverIdx != null && _hoverIdx! < widget.data.lineXLabels.length
        ? widget.data.lineXLabels[_hoverIdx!]
        : null;

    return ChartCardShell(
      isDesktop: widget.isDesktop,
      numBadge: '01. رسم بياني خطي',
      title: widget.data.backendChartTitle ?? 'اتجاه المبيعات عبر الأيام',
      subtitle: activeLabel != null ? 'تحديد اليوم: $activeLabel' : null,
      actionWidget: Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
        decoration: BoxDecoration(
          color: const Color(0xFFD1FAE5),
          borderRadius: BorderRadius.circular(5),
        ),
        child: Text(
          widget.data.trendPercentage,
          style: const TextStyle(
            fontSize: 9,
            fontWeight: FontWeight.bold,
            color: Color(0xFF065F46),
          ),
        ),
      ),
      child: Column(
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              return MouseRegion(
                cursor: SystemMouseCursors.precise,
                onHover: (event) =>
                    _updateHover(event.localPosition, constraints.maxWidth),
                onExit: (_) => setState(() => _hoverIdx = null),
                child: GestureDetector(
                  onPanUpdate: (details) =>
                      _updateHover(details.localPosition, constraints.maxWidth),
                  onPanEnd: (_) => setState(() => _hoverIdx = null),
                  child: SizedBox(
                    height: ChartCardInteractionScope.isExpandedOf(context) ? 340 : 180,
                    width: double.infinity,
                    child: CustomPaint(
                      painter: LineChartPainter(
                        normPoints: widget.data.linePoints,
                        peakIdx: widget.data.peakIndex,
                        peakTooltip: widget.data.peakTooltipText,
                        hoverIdx: _hoverIdx,
                        hoverTooltip: _hoverIdx != null
                            ? _getTooltipForIndex(_hoverIdx!)
                            : null,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(widget.data.lineXLabels.length, (idx) {
              final lbl = widget.data.lineXLabels[idx];
              final isHovered = (_hoverIdx == idx);
              return Flexible(
                child: AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 150),
                  style: TextStyle(
                    fontSize: isHovered ? 10 : 9,
                    fontWeight: isHovered ? FontWeight.bold : FontWeight.normal,
                    color: isHovered
                        ? const Color(0xFF005B41)
                        : const Color(0xFF64748B),
                  ),
                  child: Text(
                    lbl,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}
