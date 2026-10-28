import 'package:flutter/material.dart';
import '../../../analysis/models/dashboard_chart_data.dart';
import '../dashboard_chart_painters.dart';
import 'chart_card_shell.dart';

/// 13. مخطط الانتشار - علاقة السعر بعدد الوحدات المباعة
class Chart13ScatterCard extends StatefulWidget {
  final DashboardChartData data;
  final bool isDesktop;

  const Chart13ScatterCard({
    super.key,
    required this.data,
    this.isDesktop = false,
  });

  @override
  State<Chart13ScatterCard> createState() => _Chart13ScatterCardState();
}

class _Chart13ScatterCardState extends State<Chart13ScatterCard> {
  int? _hoveredIdx;

  void _updateHover(Offset localPos, Size size) {
    if (widget.data.scatterPoints.isEmpty) return;
    int? nearestIdx;
    double minDist = 28.0; // hit radius

    for (int i = 0; i < widget.data.scatterPoints.length; i++) {
      final pt = widget.data.scatterPoints[i];
      final pScaled = Offset(
        (pt.dx / 320) * (size.width - 30) + 20,
        (pt.dy / 120) * (size.height - 30) + 10,
      );
      final dist = (pScaled - localPos).distance;
      if (dist < minDist) {
        minDist = dist;
        nearestIdx = i;
      }
    }

    if (_hoveredIdx != nearestIdx) {
      setState(() => _hoveredIdx = nearestIdx);
    }
  }

  String? _getTooltip() {
    if (_hoveredIdx == null || _hoveredIdx! >= widget.data.scatterPoints.length) {
      return null;
    }
    final rawY = widget.data.backendRawValues;
    final rawX = widget.data.backendSecondaryValues;
    final labels = widget.data.backendRawLabels;
    if (rawY != null && rawX != null && _hoveredIdx! < rawY.length && _hoveredIdx! < rawX.length) {
      final pointLabel = labels != null && _hoveredIdx! < labels.length ? '${labels[_hoveredIdx!]} — ' : '';
      final xLabel = widget.data.scatterBottomLeft.replaceFirst(RegExp(r'^X:\s*'), '');
      return '$pointLabel$xLabel: ${DashboardChartData.formatBackendValue(rawX[_hoveredIdx!], unit: null)} • ${widget.data.backendValueLabel ?? 'Y'}: ${DashboardChartData.formatBackendValue(rawY[_hoveredIdx!], unit: widget.data.backendUnit)}';
    }
    final pt = widget.data.scatterPoints[_hoveredIdx!];
    final price = (pt.dx * 1.5).round();
    final qty = (140 - pt.dy).round();
    return 'السعر: $price ر.س • الكمية: $qty';
  }

  @override
  Widget build(BuildContext context) {
    final activeSubtitle = _hoveredIdx != null ? _getTooltip() : (widget.data.backendChartDescription ?? widget.data.scatterRelationLabel);

    return ChartCardShell(
      isDesktop: widget.isDesktop,
      numBadge: '13. مخطط الانتشار',
      title: widget.data.backendChartTitle ?? 'علاقة السعر بعدد الوحدات المباعة',
      subtitle: activeSubtitle,
      child: Column(
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final h = ChartCardInteractionScope.isExpandedOf(context) ? 320.0 : 170.0;
              final sz = Size(constraints.maxWidth, h);

              return MouseRegion(
                cursor: SystemMouseCursors.click,
                onHover: (e) => _updateHover(e.localPosition, sz),
                onExit: (_) => setState(() => _hoveredIdx = null),
                child: GestureDetector(
                  onPanUpdate: (d) => _updateHover(d.localPosition, sz),
                  onPanEnd: (_) => setState(() => _hoveredIdx = null),
                  child: SizedBox(
                    height: h,
                    width: double.infinity,
                    child: CustomPaint(
                      painter: ScatterPlotPainter(
                        points: widget.data.scatterPoints,
                        hoveredPointIdx: _hoveredIdx,
                        hoverTooltip: _getTooltip(),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  widget.data.scatterBottomRight,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 8,
                    color: Color(0xFF64748B),
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  widget.data.scatterBottomLeft,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 8,
                    color: Color(0xFF64748B),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
