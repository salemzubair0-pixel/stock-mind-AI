import 'package:flutter/material.dart';
import '../../../analysis/models/dashboard_chart_data.dart';
import '../dashboard_chart_painters.dart';
import 'chart_card_shell.dart';

/// 17. مخطط باريتو (80/20) - مساهمة المنتجات في إجمالي المبيعات
class Chart17ParetoCard extends StatefulWidget {
  final DashboardChartData data;
  final bool isDesktop;

  const Chart17ParetoCard({
    super.key,
    required this.data,
    this.isDesktop = false,
  });

  @override
  State<Chart17ParetoCard> createState() => _Chart17ParetoCardState();
}

class _Chart17ParetoCardState extends State<Chart17ParetoCard> {
  int? _hoverIdx;

  void _updateHover(Offset localPos, double width) {
    if (width <= 0) return;
    final count = widget.data.paretoItems.length;
    if (count == 0) return;
    final slotW = width / count;
    final idx = (localPos.dx / slotW).floor().clamp(0, count - 1).toInt();
    if (_hoverIdx != idx) {
      setState(() => _hoverIdx = idx);
    }
  }

  @override
  Widget build(BuildContext context) {
    final activeItem = (_hoverIdx != null &&
            _hoverIdx! < widget.data.paretoItems.length)
        ? widget.data.paretoItems[_hoverIdx!]
        : null;

    return ChartCardShell(
      isDesktop: widget.isDesktop,
      numBadge: '17. مخطط باريتو (80/20)',
      title: widget.data.backendChartTitle ?? 'المنتجات الأكثر مساهمة في المبيعات',
      subtitle: activeItem != null
          ? 'المحدد ${activeItem.label}: نسبة المساهمة ${activeItem.pct.round()}%'
          : (widget.data.backendRawValues != null
          ? (widget.data.backendChartDescription ?? 'النسبة التراكمية للقيم المرتبة من الأعلى إلى الأقل')
          : 'مساهمة المنتجات حسب قاعدة 80/20'),
      actionWidget: Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
        decoration: BoxDecoration(
          color: const Color(0xFFECFDF5),
          borderRadius: BorderRadius.circular(5),
          border: Border.all(color: const Color(0xFF005B41), width: 0.8),
        ),
        child: Text(
          widget.data.backendRawValues != null ? 'تراكم فعلي' : 'قاعدة 80/20',
          style: TextStyle(
            fontSize: 9,
            fontWeight: FontWeight.bold,
            color: Color(0xFF065F46),
          ),
        ),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          // Keep every product accessible without squeezing hundreds of labels
          // into one fixed-width canvas. The same scroll width is used for bars
          // and labels so hover indexes remain aligned.
          final minimumWidth = widget.data.paretoItems.length * 52.0;
          final chartWidth = minimumWidth > constraints.maxWidth
              ? minimumWidth
              : constraints.maxWidth;
          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SizedBox(
              width: chartWidth,
              child: Column(
                children: [
                  MouseRegion(
                    cursor: SystemMouseCursors.click,
                    onHover: (e) => _updateHover(e.localPosition, chartWidth),
                    onExit: (_) => setState(() => _hoverIdx = null),
                    child: GestureDetector(
                      onPanUpdate: (d) => _updateHover(d.localPosition, chartWidth),
                      onPanEnd: (_) => setState(() => _hoverIdx = null),
                      child: SizedBox(
                        height: ChartCardInteractionScope.isExpandedOf(context) ? 300 : 180,
                        width: chartWidth,
                        child: CustomPaint(
                          painter: ParetoChartPainter(
                            items: widget.data.paretoItems,
                            hoverIdx: _hoverIdx,
                            valuesAreCumulative: widget.data.backendRawValues != null,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: List.generate(widget.data.paretoItems.length, (i) {
                      final it = widget.data.paretoItems[i];
                      final isHovered = (_hoverIdx == i);
                      return SizedBox(
                        width: chartWidth / (widget.data.paretoItems.isEmpty ? 1 : widget.data.paretoItems.length),
                        child: AnimatedDefaultTextStyle(
                          duration: const Duration(milliseconds: 150),
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight: isHovered ? FontWeight.bold : FontWeight.normal,
                            color: isHovered ? const Color(0xFF005B41) : const Color(0xFF64748B),
                          ),
                          child: Text(it.label, maxLines: 1, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center),
                        ),
                      );
                    }),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
