import 'package:flutter/material.dart';
import '../../../analysis/models/dashboard_chart_data.dart';
import '../dashboard_chart_painters.dart';
import 'chart_card_shell.dart';

/// 02. رسم بياني مساحي - حجم المبيعات التراكمي عبر الزمن
/// تفاعلي بالكامل: عند التمرير بالماوس أو اللمس يتم تعقب حجم المبيعات التراكمي
class Chart02AreaCard extends StatefulWidget {
  final DashboardChartData data;
  final bool isDesktop;

  const Chart02AreaCard({
    super.key,
    required this.data,
    this.isDesktop = false,
  });

  @override
  State<Chart02AreaCard> createState() => _Chart02AreaCardState();
}

class _Chart02AreaCardState extends State<Chart02AreaCard> {
  int? _hoverIdx;

  String? _getTooltipForIndex(int idx) {
    if (idx < 0 || idx >= widget.data.areaXLabels.length) return null;
    final label = widget.data.areaXLabels[idx];
    final rawValues = widget.data.backendRawValues;
    if (rawValues != null && idx < rawValues.length) {
      final cumulative = rawValues.take(idx + 1).fold<double>(0, (sum, value) => sum + value);
      final value = DashboardChartData.formatBackendValue(cumulative, unit: widget.data.backendUnit);
      return '$label: $value (تراكمي)';
    }
    final pct = ((idx + 1) / widget.data.areaXLabels.length * 100).toInt();
    return '$label: $pct% تراكمي';
  }

  void _updateHover(Offset localPos, double width) {
    final count = widget.data.areaPoints.length;
    if (count <= 1 || width <= 0) return;
    final slotW = width / (count - 1);
    final idx = (localPos.dx / slotW).round().clamp(0, count - 1);
    if (_hoverIdx != idx) {
      setState(() => _hoverIdx = idx);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ChartCardShell(
      isDesktop: widget.isDesktop,
      numBadge: '02. رسم بياني مساحي',
      title: widget.data.backendChartTitle ?? 'حجم المبيعات التراكمي عبر الزمن',
      subtitle: _hoverIdx != null && _hoverIdx! < widget.data.areaXLabels.length
          ? 'المحدد: ${widget.data.areaXLabels[_hoverIdx!]}'
          : (widget.data.backendChartDescription ?? 'إجمالي الحجم: ${widget.data.areaTotalFormatted}'),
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
                    height: ChartCardInteractionScope.isExpandedOf(context) ? 320 : 180,
                    width: double.infinity,
                    child: CustomPaint(
                      painter: AreaChartPainter(
                        normPoints: widget.data.areaPoints,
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
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(widget.data.areaXLabels.length, (idx) {
              final lbl = widget.data.areaXLabels[idx];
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
