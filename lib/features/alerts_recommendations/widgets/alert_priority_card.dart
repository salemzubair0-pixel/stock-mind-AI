import 'package:flutter/material.dart';
import '../models/alerts_recommendations_models.dart';

class AlertPriorityCard extends StatelessWidget {
  final AlertItem alert;
  final bool isEvidenceExpanded;
  final VoidCallback onToggleEvidence;
  final VoidCallback onMarkReviewed;
  final VoidCallback onDismiss;
  final VoidCallback onGoToProduct;
  final VoidCallback? onCustomAction;

  const AlertPriorityCard({
    super.key,
    required this.alert,
    required this.isEvidenceExpanded,
    required this.onToggleEvidence,
    required this.onMarkReviewed,
    required this.onDismiss,
    required this.onGoToProduct,
    this.onCustomAction,
  });

  Widget _buildSeverityPill(AlertSeverity severity) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(
        color: severity.containerColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        severity.label,
        style: TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.bold,
          color: severity.onContainerColor,
        ),
      ),
    );
  }

  Widget _buildCategoryPill(String categoryLabel) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(
        color: const Color(0xFFEFF4FF),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        categoryLabel,
        style: const TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w500,
          color: Color(0xFF495167),
        ),
      ),
    );
  }

  Widget _buildCustomBadge(String badgeText) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: badgeText == 'جديد'
            ? const Color(0xFF6CF8BB).withValues(alpha: 0.35)
            : const Color(0xFFDCE9FF),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        badgeText,
        style: TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w600,
          color: badgeText == 'جديد'
              ? const Color(0xFF00714D)
              : const Color(0xFF0B1C30),
        ),
      ),
    );
  }

  Widget _buildReviewedBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: const Color(0xFFE5EEFF),
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.check_rounded, size: 12, color: Color(0xFF006C49)),
          SizedBox(width: 3),
          Text(
            'تمت المراجعة',
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.bold,
              color: Color(0xFF006C49),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isReviewed = alert.isReviewed;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isNarrow = constraints.maxWidth < 520;
        final cardPadding = isNarrow
            ? const EdgeInsets.all(14)
            : const EdgeInsets.all(20);
        final iconBoxSize = isNarrow ? 38.0 : 44.0;
        final iconSize = isNarrow ? 20.0 : 22.0;
        final spacing = isNarrow ? 10.0 : 16.0;

        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: alert.severity == AlertSeverity.high && !isReviewed
                  ? const Color(0xFFFFDAD6)
                  : const Color(0xFFE5EEFF),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF0F172A).withValues(alpha: 0.025),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Padding(
            padding: cardPadding,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Leading Icon
                Container(
                  width: iconBoxSize,
                  height: iconBoxSize,
                  decoration: BoxDecoration(
                    color: alert.severity.containerColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    alert.icon,
                    size: iconSize,
                    color: alert.severity.primaryColor,
                  ),
                ),
                SizedBox(width: spacing),

                // Content
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Top Tags & Time
                      if (isNarrow) ...[
                        Wrap(
                          spacing: 6,
                          runSpacing: 5,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            _buildSeverityPill(alert.severity),
                            _buildCategoryPill(alert.categoryLabel),
                            if (alert.badgeText != null)
                              _buildCustomBadge(alert.badgeText!),
                            if (isReviewed) _buildReviewedBadge(),
                            Text(
                              alert.timeAgo,
                              style: const TextStyle(
                                fontSize: 11,
                                color: Color(0xFF6E7977),
                              ),
                            ),
                          ],
                        ),
                      ] else ...[
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              child: Wrap(
                                spacing: 6,
                                runSpacing: 4,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  _buildSeverityPill(alert.severity),
                                  _buildCategoryPill(alert.categoryLabel),
                                  if (alert.badgeText != null)
                                    _buildCustomBadge(alert.badgeText!),
                                  if (isReviewed) _buildReviewedBadge(),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              alert.timeAgo,
                              style: const TextStyle(
                                fontSize: 11,
                                color: Color(0xFF6E7977),
                              ),
                            ),
                          ],
                        ),
                      ],
                      const SizedBox(height: 8),

                  // Title
                  Text(
                    alert.title,
                    style: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF0B1C30),
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 6),

                  // Description
                  Text(
                    alert.description,
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: Color(0xFF495167),
                      height: 1.55,
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Action Buttons Row
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      // View Evidence toggle button
                      if (alert.evidence != null)
                        ElevatedButton.icon(
                          onPressed: onToggleEvidence,
                          icon: Icon(
                            isEvidenceExpanded
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                            size: 15,
                            color: Colors.white,
                          ),
                          label: Text(
                            isEvidenceExpanded
                                ? 'إخفاء التفاصيل والأدلة'
                                : 'عرض التفاصيل والأدلة',
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF005C55),
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),

                      // Mark Reviewed Button
                      if (!isReviewed)
                        OutlinedButton.icon(
                          onPressed: onMarkReviewed,
                          icon: const Icon(
                            Icons.check_circle_outline_rounded,
                            size: 15,
                            color: Color(0xFF0B1C30),
                          ),
                          label: const Text(
                            'وضع علامة تمت المراجعة',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF0B1C30),
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            backgroundColor: const Color(0xFFEFF4FF),
                            side: const BorderSide(color: Color(0xFFDCE9FF)),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),

                      // Go to Product Card link button
                      if (alert.productName != null || alert.sku != null)
                        TextButton(
                          onPressed: onGoToProduct,
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 6,
                            ),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          child: const FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'الانتقال لبطاقة المنتج',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF005C55),
                                  ),
                                ),
                                SizedBox(width: 4),
                                Icon(
                                  Icons.arrow_back_rounded,
                                  size: 15,
                                  color: Color(0xFF005C55),
                                ),
                              ],
                            ),
                          ),
                        ),

                      // Custom action (e.g. طلب توريد عاجل or فحص قيود الحركات)
                      if (onCustomAction != null && alert.id == 'ALERT-002')
                        ElevatedButton.icon(
                          onPressed: onCustomAction,
                          icon: const Icon(
                            Icons.add_shopping_cart_rounded,
                            size: 15,
                            color: Colors.white,
                          ),
                          label: const Text(
                            'طلب توريد عاجل',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF005C55),
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),

                      if (alert.id == 'ALERT-002')
                        OutlinedButton.icon(
                          onPressed: onCustomAction,
                          icon: const Icon(
                            Icons.list_alt_rounded,
                            size: 15,
                            color: Color(0xFF0B1C30),
                          ),
                          label: const Text(
                            'عرض قائمة الـ 6 أصناف',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF0B1C30),
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            backgroundColor: const Color(0xFFEFF4FF),
                            side: const BorderSide(color: Color(0xFFDCE9FF)),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),

                      if (alert.id == 'ALERT-003') ...[
                        OutlinedButton.icon(
                          onPressed: onCustomAction,
                          icon: const Icon(
                            Icons.sync_alt_rounded,
                            size: 15,
                            color: Color(0xFF0B1C30),
                          ),
                          label: const Text(
                            'فحص قيود الحركات',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF0B1C30),
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            backgroundColor: const Color(0xFFEFF4FF),
                            side: const BorderSide(color: Color(0xFFDCE9FF)),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: onDismiss,
                          child: const Text(
                            'تجاهل هذا التقرير',
                            style: TextStyle(
                              fontSize: 11.5,
                              color: Color(0xFF6E7977),
                            ),
                          ),
                        ),
                      ],

                      if (alert.id == 'ALERT-004')
                        OutlinedButton.icon(
                          onPressed: onCustomAction,
                          icon: const Icon(
                            Icons.insights_rounded,
                            size: 15,
                            color: Color(0xFF0B1C30),
                          ),
                          label: const Text(
                            'استعراض المنتجات القيادية (قائمة الـ 28)',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF0B1C30),
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            backgroundColor: const Color(0xFFEFF4FF),
                            side: const BorderSide(color: Color(0xFFDCE9FF)),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  },
);
}
}
