import 'package:flutter/material.dart';
import '../../../analysis/models/dashboard_chart_data.dart';
import '../dashboard_chart_painters.dart';
import 'chart_card_shell.dart';

/// 03. رسم بياني مدمج - المبيعات وهوامش الربح الشهري
class Chart03ComboCard extends StatefulWidget {
  final DashboardChartData data;
  final bool isDesktop;

  const Chart03ComboCard({
    super.key,
    required this.data,
    this.isDesktop = false,
  });

  @override
  State<Chart03ComboCard> createState() => _Chart03ComboCardState();
}

class _Chart03ComboCardState extends State<Chart03ComboCard> {
  int? _hoverIdx;

  void _updateHover(Offset localPos, double width) {
    if (width <= 0) return;
    final count = widget.data.comboBarHeights.length;
    if (count == 0) return;
    final slotW = width / count;
    final idx = (localPos.dx / slotW).floor().clamp(0, count - 1);
    if (_hoverIdx != idx) {
      setState(() => _hoverIdx = idx);
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.data;
    return ChartCardShell(
      isDesktop: widget.isDesktop,
      numBadge: '03. رسم بياني مدمج',
      title: data.backendChartTitle ?? 'المبيعات وهوامش الربح الشهري',
      subtitle: (_hoverIdx != null &&
              _hoverIdx! < data.comboLabels.length &&
              _hoverIdx! < data.comboMargins.length)
          ? (data.backendSecondaryValues != null && _hoverIdx! < data.backendSecondaryValues!.length
              ? 'المحدد ${data.comboLabels[_hoverIdx!]}: ${data.backendSeriesLabels != null && data.backendSeriesLabels!.length > 1 ? data.backendSeriesLabels![1] : 'السلسلة الثانية'} ${DashboardChartData.formatBackendValue(data.backendSecondaryValues![_hoverIdx!], unit: data.backendUnit)}'
              : 'المحدد ${data.comboLabels[_hoverIdx!]}: هامش ${(data.comboMargins[_hoverIdx!] * 100).toStringAsFixed(1)}%')
          : (data.backendChartDescription ?? 'المبيعات بالأعمدة وهوامش الربح بالمنحنى'),
      actionWidget: Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
        decoration: BoxDecoration(
          color: const Color(0xFFECFDF5),
          borderRadius: BorderRadius.circular(5),
          border: Border.all(color: const Color(0xFF005B41), width: 0.8),
        ),
        child: Text(
          data.comboMarginBadge,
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
                cursor: SystemMouseCursors.click,
                onHover: (e) =>
                    _updateHover(e.localPosition, constraints.maxWidth),
                onExit: (_) => setState(() => _hoverIdx = null),
                child: GestureDetector(
                  onPanUpdate: (d) =>
                      _updateHover(d.localPosition, constraints.maxWidth),
                  onPanEnd: (_) => setState(() => _hoverIdx = null),
                  child: SizedBox(
                    height: ChartCardInteractionScope.isExpandedOf(context) ? 340 : 180,
                    width: double.infinity,
                    child: CustomPaint(
                      painter: CombinedChartPainter(
                        barHeights: data.comboBarHeights,
                        margins: data.comboMargins,
                        badge: data.comboMarginBadge,
                        hoverIdx: _hoverIdx,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(data.comboLabels.length, (i) {
              final isHovered = (_hoverIdx == i);
              return Flexible(
                child: AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 150),
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: isHovered ? FontWeight.bold : FontWeight.normal,
                    color: isHovered
                        ? const Color(0xFF005B41)
                        : const Color(0xFF64748B),
                  ),
                  child: Text(
                    data.comboLabels[i],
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
