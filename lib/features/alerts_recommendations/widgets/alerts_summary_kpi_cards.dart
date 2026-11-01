import 'package:flutter/material.dart';

class AlertsSummaryKpiCards extends StatelessWidget {
  final int totalAlerts;
  final int needReviewCount;
  final int opportunitiesCount;
  final int dataQualityCount;
  final int impactedProductsCount;

  const AlertsSummaryKpiCards({
    super.key,
    required this.totalAlerts,
    required this.needReviewCount,
    required this.opportunitiesCount,
    required this.dataQualityCount,
    required this.impactedProductsCount,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        // Determine number of columns based on width
        int crossAxisCount;
        double childAspectRatio;

        if (width >= 1150) {
          crossAxisCount = 5;
          childAspectRatio = 1.35;
        } else if (width >= 750) {
          crossAxisCount = 3;
          childAspectRatio = 1.45;
        } else if (width >= 480) {
          crossAxisCount = 2;
          childAspectRatio = 1.4;
        } else {
          crossAxisCount = 1;
          childAspectRatio = 2.2;
        }

        final cards = [
          _buildKpiCard(
            title: 'إجمالي التنبيهات',
            titleColor: const Color(0xFF3E4947),
            value: '$totalAlerts',
            unit: 'تنبيهات',
            valueColor: const Color(0xFF0B1C30),
            subtitle: 'نتائج مكتشفة في الملف الحالي',
            icon: Icons.notifications_none_rounded,
            iconBgColor: const Color(0xFF005C55).withValues(alpha: 0.1),
            iconColor: const Color(0xFF005C55),
            footerIcon: null,
            footerCustomWidget: Row(
              children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Color(0xFF005C55),
                  ),
                ),
                const SizedBox(width: 6),
                const Text(
                  'القيم من التحليل الحالي',
                  style: TextStyle(
                    fontSize: 11,
                    color: Color(0xFF495167),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          _buildKpiCard(
            title: 'لم تتم مراجعتها',
            titleColor: const Color(0xFFBA1A1A),
            value: '$needReviewCount',
            unit: 'ملاحظات',
            valueColor: const Color(0xFFBA1A1A),
            subtitle: 'داخل الشاشة المفتوحة حاليًا فقط',
            icon: Icons.crisis_alert_rounded,
            iconBgColor: const Color(0xFFFFDAD6),
            iconColor: const Color(0xFFBA1A1A),
            footerIcon: Icons.priority_high_rounded,
            footerText: 'حالة مؤقتة للعرض الحالي',
            footerTextColor: const Color(0xFFBA1A1A),
          ),
          _buildKpiCard(
            title: 'التوصيات المتاحة',
            titleColor: const Color(0xFF006C49),
            value: '$opportunitiesCount',
            unit: 'توصيات',
            valueColor: const Color(0xFF0B1C30),
            subtitle: 'مرتبطة بنتائج التحليل',
            icon: Icons.trending_up_rounded,
            iconBgColor: const Color(0xFF6CF8BB).withValues(alpha: 0.35),
            iconColor: const Color(0xFF006C49),
            footerIcon: Icons.arrow_upward_rounded,
            footerText: 'استرشادية ولا تنفذ إجراءً تلقائيًا',
            footerTextColor: const Color(0xFF006C49),
          ),
          _buildKpiCard(
            title: 'أنواع الملاحظات المكتشفة',
            titleColor: const Color(0xFF495167),
            value: '$dataQualityCount',
            unit: 'أنواع',
            valueColor: const Color(0xFF0B1C30),
            subtitle: 'وفق فحوصات الملف المتاحة',
            icon: Icons.fact_check_outlined,
            iconBgColor: const Color(0xFFE5EEFF),
            iconColor: const Color(0xFF495167),
            footerIcon: Icons.info_outline_rounded,
            footerText: 'لا تشمل الفحوصات غير المتاحة',
            footerTextColor: const Color(0xFF495167),
          ),
          _buildKpiCard(
            title: 'الأصناف المذكورة',
            titleColor: const Color(0xFF3E4947),
            value: '$impactedProductsCount',
            unit: 'صنفاً',
            valueColor: const Color(0xFF0B1C30),
            subtitle: 'أصناف فريدة ضمن النتائج المتاحة',
            icon: Icons.inventory_2_outlined,
            iconBgColor: const Color(0xFF0F766E).withValues(alpha: 0.12),
            iconColor: const Color(0xFF005C55),
            footerIcon: null,
            footerText: 'قد يظهر الصنف في أكثر من تنبيه',
            footerTextColor: const Color(0xFF495167),
          ),
        ];

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            childAspectRatio: childAspectRatio,
            crossAxisSpacing: 14,
            mainAxisSpacing: 14,
          ),
          itemCount: cards.length,
          itemBuilder: (context, index) => cards[index],
        );
      },
    );
  }

  Widget _buildKpiCard({
    required String title,
    required Color titleColor,
    required String value,
    required String unit,
    required Color valueColor,
    required String subtitle,
    required IconData icon,
    required Color iconBgColor,
    required Color iconColor,
    IconData? footerIcon,
    String? footerText,
    Color? footerTextColor,
    Widget? footerCustomWidget,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5EEFF), width: 1),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.025),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Top Row: Title & Icon
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: titleColor,
                  ),
                ),
              ),
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: iconBgColor,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  icon,
                  size: 19,
                  color: iconColor,
                ),
              ),
            ],
          ),

          // Middle: Value & Subtitle
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      color: valueColor,
                      height: 1.1,
                    ),
                  ),
                  const SizedBox(width: 5),
                  Text(
                    unit,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF64748B),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 11,
                  color: Color(0xFF64748B),
                ),
              ),
            ],
          ),

          // Footer
          if (footerCustomWidget != null)
            footerCustomWidget
          else if (footerText != null)
            Row(
              children: [
                if (footerIcon != null) ...[
                  Icon(
                    footerIcon,
                    size: 13,
                    color: footerTextColor ?? const Color(0xFF64748B),
                  ),
                  const SizedBox(width: 4),
                ],
                Expanded(
                  child: Text(
                    footerText,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                      color: footerTextColor ?? const Color(0xFF64748B),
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
