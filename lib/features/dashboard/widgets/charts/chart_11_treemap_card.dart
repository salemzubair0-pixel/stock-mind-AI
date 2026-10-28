import 'package:flutter/material.dart';
import '../../../analysis/models/dashboard_chart_data.dart';
import 'chart_card_shell.dart';

/// 11. خريطة شجرة - مساهمة الفئات في إجمالي المبيعات
/// تفاعلي: عند التمرير بالماوس فوق أي كتلة يتم تكبيرها وإبراز مساهمتها في المبيعات
class Chart11TreemapCard extends StatefulWidget {
  final DashboardChartData data;
  final bool isDesktop;

  const Chart11TreemapCard({
    super.key,
    required this.data,
    this.isDesktop = false,
  });

  @override
  State<Chart11TreemapCard> createState() => _Chart11TreemapCardState();
}

class _Chart11TreemapCardState extends State<Chart11TreemapCard> {
  int? _hoveredBlock;

  @override
  Widget build(BuildContext context) {
    String? subtitleText;
    if (_hoveredBlock == 1) {
      subtitleText = '${widget.data.treemap.block1Title}: ${widget.data.treemap.block1Amount} (${widget.data.treemap.block1Subtitle})';
    } else if (_hoveredBlock == 2) {
      subtitleText = '${widget.data.treemap.block2Title}: ${widget.data.treemap.block2Amount}';
    } else if (_hoveredBlock == 3) {
      subtitleText = '${widget.data.treemap.block3Title}: ${widget.data.treemap.block3Amount}';
    } else if (_hoveredBlock == 4) {
      subtitleText = '${widget.data.treemap.block4Title}: ${widget.data.treemap.block4Amount}';
    }

    return ChartCardShell(
      isDesktop: widget.isDesktop,
      numBadge: '11. خريطة شجرة',
      title: widget.data.backendChartTitle ?? 'مساهمة الفئات في إجمالي المبيعات',
      subtitle: subtitleText,
      child: SizedBox(
        height: ChartCardInteractionScope.isExpandedOf(context) ? 320 : 180,
        child: Row(
          children: [
            // Left large block
            Expanded(
              flex: 55,
              child: MouseRegion(
                cursor: SystemMouseCursors.click,
                onEnter: (_) => setState(() => _hoveredBlock = 1),
                onExit: (_) => setState(() => _hoveredBlock = null),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: _hoveredBlock == 1
                        ? const Color(0xFF004D37)
                        : const Color(0xFF005B41),
                    borderRadius: BorderRadius.circular(6),
                    border: _hoveredBlock == 1
                        ? Border.all(color: Colors.white, width: 1.5)
                        : null,
                    boxShadow: _hoveredBlock == 1
                        ? [
                            BoxShadow(
                              color: const Color(0xFF005B41).withValues(alpha: 0.4),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            )
                          ]
                        : null,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.data.treemap.block1Title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 2),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          widget.data.treemap.block1Amount,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                      const Spacer(),
                      Text(
                        widget.data.treemap.block1Subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 9,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 6),

            // Right column split
            Expanded(
              flex: 45,
              child: Column(
                children: [
                  Expanded(
                    child: MouseRegion(
                      cursor: SystemMouseCursors.click,
                      onEnter: (_) => setState(() => _hoveredBlock = 2),
                      onExit: (_) => setState(() => _hoveredBlock = null),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        width: double.infinity,
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: _hoveredBlock == 2
                              ? const Color(0xFF0F766E)
                              : const Color(0xFF0D9488),
                          borderRadius: BorderRadius.circular(6),
                          border: _hoveredBlock == 2
                              ? Border.all(color: Colors.white, width: 1.5)
                              : null,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.data.treemap.block2Title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                widget.data.treemap.block2Amount,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Expanded(
                    child: Row(
                      children: [
                        Expanded(
                          child: MouseRegion(
                            cursor: SystemMouseCursors.click,
                            onEnter: (_) => setState(() => _hoveredBlock = 3),
                            onExit: (_) => setState(() => _hoveredBlock = null),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: _hoveredBlock == 3
                                    ? const Color(0xFF1E293B)
                                    : const Color(0xFF334155),
                                borderRadius: BorderRadius.circular(6),
                                border: _hoveredBlock == 3
                                    ? Border.all(color: Colors.white, width: 1.5)
                                    : null,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    widget.data.treemap.block3Title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 8,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      widget.data.treemap.block3Amount,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 9,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: MouseRegion(
                            cursor: SystemMouseCursors.click,
                            onEnter: (_) => setState(() => _hoveredBlock = 4),
                            onExit: (_) => setState(() => _hoveredBlock = null),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: _hoveredBlock == 4
                                    ? const Color(0xFF475569)
                                    : const Color(0xFF64748B),
                                borderRadius: BorderRadius.circular(6),
                                border: _hoveredBlock == 4
                                    ? Border.all(color: Colors.white, width: 1.5)
                                    : null,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    widget.data.treemap.block4Title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 8,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      widget.data.treemap.block4Amount,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 9,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
