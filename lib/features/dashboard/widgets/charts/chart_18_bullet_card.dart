import 'package:flutter/material.dart';
import '../../../analysis/models/dashboard_chart_data.dart';
import 'chart_card_shell.dart';

/// 18. المؤشر النقطي (Bullet) - مخطط المؤشر النقطي مقابل الهدف
class Chart18BulletCard extends StatefulWidget {
  final DashboardChartData data;
  final bool isDesktop;

  const Chart18BulletCard({
    super.key,
    required this.data,
    this.isDesktop = false,
  });

  @override
  State<Chart18BulletCard> createState() => _Chart18BulletCardState();
}

class _Chart18BulletCardState extends State<Chart18BulletCard> {
  int? _hoveredIdx;

  Widget _buildSingleBulletItem(int idx, BulletMetricItem item) {
    final isHovered = (_hoveredIdx == idx);

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hoveredIdx = idx),
      onExit: (_) => setState(() => _hoveredIdx = null),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        decoration: BoxDecoration(
          color: isHovered ? const Color(0xFFF0FDF4) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isHovered
                ? const Color(0xFF005B41).withValues(alpha: 0.35)
                : Colors.transparent,
            width: 1,
          ),
          boxShadow: isHovered
              ? [
                  BoxShadow(
                    color: const Color(0xFF005B41).withValues(alpha: 0.06),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  )
                ]
              : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: AnimatedDefaultTextStyle(
                    duration: const Duration(milliseconds: 150),
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight:
                          isHovered ? FontWeight.w900 : FontWeight.bold,
                      color: isHovered
                          ? const Color(0xFF005B41)
                          : const Color(0xFF0F172A),
                    ),
                    child: Text(
                      item.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: isHovered
                        ? const Color(0xFFD1FAE5)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    item.ratioStr,
                    style: const TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF005B41),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 5),
            LayoutBuilder(
              builder: (context, constraints) {
                final w = constraints.maxWidth;
                return SizedBox(
                  height: 22,
                  child: Stack(
                    alignment: Alignment.centerLeft,
                    children: [
                      // Background grey range
                      Container(
                        height: 14,
                        decoration: BoxDecoration(
                          color: const Color(0xFFE2E8F0),
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                      // Actual progress bar
                      FractionallySizedBox(
                        widthFactor: item.actualWidthFactor.clamp(0.0, 1.0),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 150),
                          height: isHovered ? 11 : 8,
                          decoration: BoxDecoration(
                            color: isHovered
                                ? const Color(0xFF007A56)
                                : item.barColor,
                            borderRadius: BorderRadius.circular(2.5),
                            boxShadow: isHovered
                                ? [
                                    BoxShadow(
                                      color: const Color(0xFF005B41)
                                          .withValues(alpha: 0.35),
                                      blurRadius: 4,
                                      offset: const Offset(0, 1),
                                    )
                                  ]
                                : null,
                          ),
                        ),
                      ),
                      // Target marker line
                      Positioned(
                        left: (item.targetMarkerFactor * w)
                            .clamp(4.0, w > 8 ? w - 6 : 4.0),
                        top: (22 - (isHovered ? 20.0 : 18.0)) / 2,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 150),
                          width: isHovered ? 4 : 3,
                          height: isHovered ? 20 : 18,
                          decoration: BoxDecoration(
                            color: const Color(0xFFDC2626),
                            borderRadius: BorderRadius.circular(1),
                            boxShadow: isHovered
                                ? [
                                    BoxShadow(
                                      color: const Color(0xFFDC2626)
                                          .withValues(alpha: 0.5),
                                      blurRadius: 4,
                                      offset: const Offset(0, 1),
                                    )
                                  ]
                                : null,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 3),
            Text(
              isHovered
                  ? '${item.targetLabel} (تجاوز الهدف المحقق)'
                  : item.targetLabel,
              style: TextStyle(
                fontSize: 8,
                fontWeight: isHovered ? FontWeight.bold : FontWeight.normal,
                color: isHovered
                    ? const Color(0xFF065F46)
                    : const Color(0xFF64748B),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ChartCardShell(
      isDesktop: widget.isDesktop,
      numBadge: '18. المؤشر النقطي (Bullet)',
      title: widget.data.backendChartTitle ?? 'مخطط المؤشر النقطي مقابل الهدف',
      subtitle: widget.data.backendChartDescription,
      child: Column(
        children: [
          _buildSingleBulletItem(1, widget.data.bullet1),
          if (widget.data.backendRawValues == null) ...[
            const SizedBox(height: 6),
            _buildSingleBulletItem(2, widget.data.bullet2),
          ],
        ],
      ),
    );
  }
}
