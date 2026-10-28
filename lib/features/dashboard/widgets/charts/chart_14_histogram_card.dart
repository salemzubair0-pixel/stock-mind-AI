import 'package:flutter/material.dart';
import '../../../analysis/models/dashboard_chart_data.dart';
import 'chart_card_shell.dart';

/// 14. المدرج التكراري - توزيع قيم الفواتير الشرائية
/// تفاعلي: عند التمرير بالماوس فوق أي عمود تكراري يبرز العمود ويظهر عدد الفواتير ونطاقها
class Chart14HistogramCard extends StatefulWidget {
  final DashboardChartData data;
  final bool isDesktop;

  const Chart14HistogramCard({
    super.key,
    required this.data,
    this.isDesktop = false,
  });

  @override
  State<Chart14HistogramCard> createState() => _Chart14HistogramCardState();
}

class _Chart14HistogramCardState extends State<Chart14HistogramCard> {
  int? _hoveredBin;

  @override
  Widget build(BuildContext context) {
    final activeBin = (_hoveredBin != null &&
            _hoveredBin! < widget.data.histogramBins.length)
        ? widget.data.histogramBins[_hoveredBin!]
        : null;

    final isExpanded = ChartCardInteractionScope.isExpandedOf(context);
    final barMaxHeight = isExpanded ? 200.0 : 52.0;

    return ChartCardShell(
      isDesktop: widget.isDesktop,
      numBadge: '14. المدرج التكراري',
      title: widget.data.backendChartTitle ?? 'توزيع قيم الفواتير الشرائية',
      subtitle: activeBin != null
          ? 'النطاق ${activeBin.label}: ${activeBin.count} فاتورة'
          : widget.data.histogramCountLabel,
      child: SizedBox(
        height: ChartCardInteractionScope.isExpandedOf(context) ? 300 : 180,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: List.generate(widget.data.histogramBins.length, (idx) {
            final bin = widget.data.histogramBins[idx];
            final isHovered = (_hoveredBin == idx);

            return Flexible(
              child: MouseRegion(
                cursor: SystemMouseCursors.click,
                onEnter: (_) => setState(() => _hoveredBin = idx),
                onExit: (_) => setState(() => _hoveredBin = null),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  transform: Matrix4.translationValues(0, isHovered ? -5 : 0, 0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: AnimatedDefaultTextStyle(
                          duration: const Duration(milliseconds: 180),
                          style: TextStyle(
                            fontSize: isHovered ? 9 : 8,
                            fontWeight: FontWeight.bold,
                            color: isHovered
                                ? const Color(0xFF005B41)
                                : const Color(0xFF0F172A),
                          ),
                          child: Text(bin.count),
                        ),
                      ),
                      const SizedBox(height: 2),
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        width: isHovered ? 36 : 32,
                        height: (barMaxHeight * bin.height).clamp(6.0, barMaxHeight),
                        decoration: BoxDecoration(
                          color: isHovered
                              ? const Color(0xFF005B41)
                              : (bin.isPeak
                                  ? const Color(0xFF005B41)
                                  : const Color(0xFF0D9488)
                                      .withValues(alpha: 0.6)),
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(3),
                          ),
                          boxShadow: isHovered
                              ? [
                                  BoxShadow(
                                    color: const Color(0xFF005B41)
                                        .withValues(alpha: 0.35),
                                    blurRadius: 6,
                                    offset: const Offset(0, 2),
                                  )
                                ]
                              : null,
                        ),
                      ),
                      const SizedBox(height: 4),
                      AnimatedDefaultTextStyle(
                        duration: const Duration(milliseconds: 180),
                        style: TextStyle(
                          fontSize: isHovered ? 9 : 8,
                          fontWeight:
                              isHovered ? FontWeight.bold : FontWeight.normal,
                          color: isHovered
                              ? const Color(0xFF005B41)
                              : const Color(0xFF64748B),
                        ),
                        child: Text(
                          bin.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}
