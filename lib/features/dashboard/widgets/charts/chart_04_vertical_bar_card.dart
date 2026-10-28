import 'package:flutter/material.dart';
import '../../../analysis/models/dashboard_chart_data.dart';
import 'chart_card_shell.dart';

/// 04. أعمدة رأسية - مقارنة المبيعات حسب الفئة
/// تفاعلي: عند التمرير بالماوس فوق أي عمود يرتفع العمود وتبرز قيمته الفردية
class Chart04VerticalBarCard extends StatefulWidget {
  final DashboardChartData data;
  final bool isDesktop;

  const Chart04VerticalBarCard({
    super.key,
    required this.data,
    this.isDesktop = false,
  });

  @override
  State<Chart04VerticalBarCard> createState() => _Chart04VerticalBarCardState();
}

class _Chart04VerticalBarCardState extends State<Chart04VerticalBarCard> {
  int? _hoveredIndex;

  @override
  Widget build(BuildContext context) {
    final activeCat = (_hoveredIndex != null && _hoveredIndex! < widget.data.topCategories.length)
        ? widget.data.topCategories[_hoveredIndex!]
        : null;

    return ChartCardShell(
      isDesktop: widget.isDesktop,
      numBadge: '04. أعمدة رأسية',
      title: widget.data.backendChartTitle ?? 'مقارنة المبيعات حسب الفئة',
      subtitle: activeCat != null
          ? 'المحدد: ${activeCat.label} (${activeCat.value})'
          : widget.data.categoriesSubtitle,
      child: SizedBox(
        height: ChartCardInteractionScope.isExpandedOf(context) ? 340 : 180,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: List.generate(widget.data.topCategories.length, (idx) {
            final cat = widget.data.topCategories[idx];
            final isHovered = (_hoveredIndex == idx);

            return Flexible(
              child: MouseRegion(
                cursor: SystemMouseCursors.click,
                onEnter: (_) => setState(() => _hoveredIndex = idx),
                onExit: (_) => setState(() => _hoveredIndex = null),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  curve: Curves.easeOutCubic,
                  transform: Matrix4.translationValues(
                    0,
                    isHovered ? -6 : 0,
                    0,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: AnimatedDefaultTextStyle(
                          duration: const Duration(milliseconds: 180),
                          style: TextStyle(
                            fontSize: isHovered ? 10 : 9,
                            fontWeight: FontWeight.bold,
                            color: isHovered
                                ? const Color(0xFF005B41)
                                : const Color(0xFF0F172A),
                          ),
                          child: Text(cat.value),
                        ),
                      ),
                      const SizedBox(height: 4),
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        width: isHovered ? 32 : 28,
                        height: (ChartCardInteractionScope.isExpandedOf(context) ? 230 : 85) * cat.factor,
                        decoration: BoxDecoration(
                          color: isHovered ? const Color(0xFF005B41) : cat.color,
                          borderRadius: BorderRadius.circular(isHovered ? 6 : 4),
                          boxShadow: isHovered
                              ? [
                                  BoxShadow(
                                    color: const Color(0xFF005B41)
                                        .withValues(alpha: 0.3),
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  ),
                                ]
                              : null,
                        ),
                      ),
                      const SizedBox(height: 6),
                      AnimatedDefaultTextStyle(
                        duration: const Duration(milliseconds: 180),
                        style: TextStyle(
                          fontSize: isHovered ? 10 : 9,
                          fontWeight:
                              isHovered ? FontWeight.bold : FontWeight.normal,
                          color: isHovered
                              ? const Color(0xFF005B41)
                              : const Color(0xFF64748B),
                        ),
                        child: Text(
                          cat.label,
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
