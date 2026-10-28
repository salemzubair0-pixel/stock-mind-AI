import 'package:flutter/material.dart';
import '../../../analysis/models/dashboard_chart_data.dart';
import 'chart_card_shell.dart';

/// 05. أعمدة أفقية - ترتيب المنتجات ذات القيم المتاحة
/// تفاعلي: عند التمرير بالماوس فوق أي منتج يبرز صف المنتج ويكبر شريط الإنجاز وتظهر نسبته
class Chart05HorizontalBarCard extends StatefulWidget {
  final DashboardChartData data;
  final bool isDesktop;

  const Chart05HorizontalBarCard({
    super.key,
    required this.data,
    this.isDesktop = false,
  });

  @override
  State<Chart05HorizontalBarCard> createState() =>
      _Chart05HorizontalBarCardState();
}

class _Chart05HorizontalBarCardState extends State<Chart05HorizontalBarCard> {
  int? _hoveredIndex;
  late final ScrollController _productsScrollController;

  @override
  void initState() {
    super.initState();
    _productsScrollController = ScrollController();
  }

  @override
  void dispose() {
    _productsScrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final activeProduct = (_hoveredIndex != null &&
            _hoveredIndex! < widget.data.bestSellers.length)
        ? widget.data.bestSellers[_hoveredIndex!]
        : null;

    return ChartCardShell(
      isDesktop: widget.isDesktop,
      numBadge: '05. أعمدة أفقية',
      title: widget.data.backendChartTitle ?? 'المنتجات مرتبة حسب الأداء',
      subtitle: activeProduct != null
          ? (widget.data.backendRawValues != null
              ? 'المحدد: ${activeProduct.name} — ${activeProduct.amount} ${widget.data.backendValueLabel ?? ''}'
              : 'المحدد: ${activeProduct.name} - حصة ${(activeProduct.ratio * 100).toStringAsFixed(1)}%')
          : widget.data.backendChartDescription,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: ChartCardInteractionScope.isExpandedOf(context)
              ? 560
              : (widget.isDesktop ? 310 : 280),
        ),
        child: Scrollbar(
          controller: _productsScrollController,
          thumbVisibility: widget.isDesktop,
          child: ListView.builder(
            controller: _productsScrollController,
            padding: EdgeInsets.zero,
            itemCount: widget.data.bestSellers.length,
            itemBuilder: (context, idx) {
              final item = widget.data.bestSellers[idx];
              final isHovered = (_hoveredIndex == idx);

              return MouseRegion(
                  cursor: SystemMouseCursors.click,
                  onEnter: (_) => setState(() => _hoveredIndex = idx),
                  onExit: (_) => setState(() => _hoveredIndex = null),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                    margin: const EdgeInsets.only(bottom: 6),
                    decoration: BoxDecoration(
                      color: isHovered ? const Color(0xFFF1F5F9) : Colors.transparent,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: AnimatedDefaultTextStyle(
                                duration: const Duration(milliseconds: 180),
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: isHovered ? FontWeight.w900 : FontWeight.bold,
                                  color: isHovered ? const Color(0xFF005B41) : const Color(0xFF0F172A),
                                ),
                                child: Text(item.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                              ),
                            ),
                            const SizedBox(width: 8),
                            AnimatedDefaultTextStyle(
                              duration: const Duration(milliseconds: 180),
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF005B41),
                              ),
                              child: Text(item.amount),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            height: isHovered ? 11 : 8,
                            child: LinearProgressIndicator(
                              value: item.ratio,
                              backgroundColor: const Color(0xFFE2E8F0),
                              valueColor: AlwaysStoppedAnimation<Color>(
                                isHovered ? const Color(0xFF005B41) : item.color,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              );
            },
          ),
        ),
      ),
    );
  }
}
