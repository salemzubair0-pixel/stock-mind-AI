import 'package:flutter/material.dart';
import '../../../analysis/models/dashboard_chart_data.dart';
import 'chart_card_shell.dart';

/// 12. مخطط الشلال - يوضح أثر خصم التكلفة من المبيعات
/// تفاعلي: عند التمرير بالماوس فوق أي عمود (إيراد، تكلفة، مصاريف، ربح) يبرز العمود وتتضح مساهمته
class Chart12WaterfallCard extends StatefulWidget {
  final DashboardChartData data;
  final bool isDesktop;

  const Chart12WaterfallCard({
    super.key,
    required this.data,
    this.isDesktop = false,
  });

  @override
  State<Chart12WaterfallCard> createState() => _Chart12WaterfallCardState();
}

class _Chart12WaterfallCardState extends State<Chart12WaterfallCard> {
  int? _hoveredCol;

  @override
  Widget build(BuildContext context) {
    String? subtitleText;
    final backendLabels = widget.data.backendRawLabels;
    final backendValues = widget.data.backendRawValues;
    if (backendLabels != null && backendValues != null && _hoveredCol != null &&
        _hoveredCol! < backendLabels.length && _hoveredCol! < backendValues.length) {
      subtitleText = '${backendLabels[_hoveredCol!]}: ${DashboardChartData.formatBackendValue(backendValues[_hoveredCol!], unit: widget.data.backendUnit)}';
    } else if (_hoveredCol == 0) {
      subtitleText = 'إجمالي الإيرادات: ${widget.data.revenueStr} (تدفق إيجابي)';
    } else if (_hoveredCol == 1) {
      subtitleText = 'تكلفة البضاعة المباعة: ${widget.data.cogsStr} (تُخصم من المبيعات)';
    } else if (_hoveredCol == 2) {
      subtitleText = 'المصاريف التشغيلية والخصومات: ${widget.data.discountsStr}';
    } else if (_hoveredCol == 3) {
      subtitleText = 'صافي مجمل الربح المحقق: ${widget.data.grossProfitStr}';
    }

    return ChartCardShell(
      isDesktop: widget.isDesktop,
      numBadge: '12. مخطط الشلال',
      title: widget.data.backendChartTitle ?? 'من المبيعات إلى الربح',
      subtitle: subtitleText ?? (widget.data.backendChartDescription ?? 'صافي الربح المحقق: ${widget.data.waterfallNetFormatted}'),
      child: SizedBox(
        height: ChartCardInteractionScope.isExpandedOf(context) ? 300 : 180,
        child: widget.data.backendRawValues != null && widget.data.backendRawLabels != null
            ? _buildBackendWaterfall(
                widget.data.backendRawValues!,
                widget.data.backendRawLabels!,
                expanded: ChartCardInteractionScope.isExpandedOf(context),
              )
            : Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            // Revenue (Green)
            _buildWaterfallColumn(
              index: 0,
              label: 'الإيراد',
              amount: widget.data.revenueStr,
              height: ChartCardInteractionScope.isExpandedOf(context) ? 190 : 70,
              color: const Color(0xFF005B41),
            ),
            // COGS (Red negative)
            _buildWaterfallColumn(
              index: 1,
              label: 'التكلفة',
              amount: widget.data.cogsStr,
              height: ChartCardInteractionScope.isExpandedOf(context) ? 120 : 42,
              color: const Color(0xFFDC2626),
              offsetY: 28,
            ),
            // Discounts (Red)
            _buildWaterfallColumn(
              index: 2,
              label: 'المصاريف',
              amount: widget.data.discountsStr,
              height: ChartCardInteractionScope.isExpandedOf(context) ? 65 : 22,
              color: const Color(0xFFDC2626),
              offsetY: 20,
            ),
            // Net Gross Profit (Teal)
            _buildWaterfallColumn(
              index: 3,
              label: 'مجمل الربح',
              amount: widget.data.grossProfitStr,
              height: ChartCardInteractionScope.isExpandedOf(context) ? 95 : 35,
              color: const Color(0xFF0D9488),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBackendWaterfall(
    List<double> values,
    List<String> labels, {
    required bool expanded,
  }) {
    // BackendChartSpec validates the accounting relationship before a waterfall
    // reaches this widget: sales - cost = profit, with all values non-negative.
    if (values.length != 3 || labels.length != 3 || values[0] <= 0) {
      return const Center(
        child: Text(
          'لا تتوفر قيم متطابقة لعرض مخطط الشلال.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 11, color: Color(0xFF64748B)),
        ),
      );
    }

    final maxValue = values[0];
    final chartHeight = expanded ? 210.0 : 80.0;
    final salesHeight = (values[0] / maxValue * chartHeight).clamp(0.0, chartHeight).toDouble();
    final costHeight = (values[1] / maxValue * chartHeight).clamp(0.0, chartHeight).toDouble();
    final profitHeight = (values[2] / maxValue * chartHeight).clamp(0.0, chartHeight).toDouble();
    final segmentTops = <double>[
      chartHeight - salesHeight,
      chartHeight - salesHeight,
      chartHeight - profitHeight,
    ];
    final segmentHeights = <double>[salesHeight, costHeight, profitHeight];
    final colors = <Color>[
      const Color(0xFF0F766E),
      const Color(0xFFDC6262),
      const Color(0xFF2563EB),
    ];

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: List.generate(3, (index) {
        final amount = DashboardChartData.formatBackendValue(
          values[index],
          unit: widget.data.backendUnit,
        );
        return Flexible(
          child: MouseRegion(
            cursor: SystemMouseCursors.click,
            onEnter: (_) => setState(() => _hoveredCol = index),
            onExit: (_) => setState(() => _hoveredCol = null),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    amount,
                    style: TextStyle(
                      fontSize: _hoveredCol == index ? 10 : 9,
                      fontWeight: FontWeight.w800,
                      color: _hoveredCol == index ? colors[index] : const Color(0xFF0F172A),
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                SizedBox(
                  height: chartHeight,
                  width: 44,
                  child: Stack(
                    alignment: Alignment.topCenter,
                    children: [
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 0,
                        child: Container(height: 1, color: const Color(0xFFCBD5E1)),
                      ),
                      if (segmentHeights[index] > 0)
                        Positioned(
                          top: segmentTops[index],
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 160),
                            width: _hoveredCol == index ? 29 : 25,
                            height: segmentHeights[index],
                            decoration: BoxDecoration(
                              color: colors[index],
                              borderRadius: BorderRadius.circular(3),
                              boxShadow: _hoveredCol == index
                                  ? [BoxShadow(color: colors[index].withValues(alpha: 0.25), blurRadius: 7, offset: const Offset(0, 2))]
                                  : null,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  labels[index],
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: _hoveredCol == index ? 9 : 8,
                    fontWeight: _hoveredCol == index ? FontWeight.w800 : FontWeight.w500,
                    color: _hoveredCol == index ? colors[index] : const Color(0xFF64748B),
                  ),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }

  Widget _buildWaterfallColumn({
    required int index,
    required String label,
    required String amount,
    required double height,
    required Color color,
    double offsetY = 0,
  }) {
    final isHovered = (_hoveredCol == index);

    return Flexible(
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hoveredCol = index),
        onExit: (_) => setState(() => _hoveredCol = null),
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
                    fontWeight: isHovered ? FontWeight.w900 : FontWeight.bold,
                    color: isHovered ? color : const Color(0xFF0F172A),
                  ),
                  child: Text(amount),
                ),
              ),
              const SizedBox(height: 3),
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                margin: EdgeInsets.only(bottom: offsetY),
                width: isHovered ? 28 : 24,
                height: height,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(isHovered ? 5 : 3),
                  boxShadow: isHovered
                      ? [
                          BoxShadow(
                            color: color.withValues(alpha: 0.35),
                            blurRadius: 8,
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
                  fontWeight: isHovered ? FontWeight.bold : FontWeight.normal,
                  color: isHovered ? color : const Color(0xFF64748B),
                ),
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
