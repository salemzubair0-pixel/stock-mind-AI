import 'package:flutter/material.dart';
import '../models/alerts_recommendations_models.dart';

class AlertPriorityCard extends StatelessWidget {
  final AlertItem alert;
  final bool isEvidenceExpanded;
  final VoidCallback onToggleEvidence;
  final VoidCallback onMarkReviewed;
  final VoidCallback onDismiss;

  const AlertPriorityCard({
    super.key,
    required this.alert,
    required this.isEvidenceExpanded,
    required this.onToggleEvidence,
    required this.onMarkReviewed,
    required this.onDismiss,
  });

  Widget _buildPill(String text, Color background, Color foreground) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.bold,
          color: foreground,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final severity = alert.severity;
    final isNarrow = MediaQuery.sizeOf(context).width < 650;

    return Container(
      padding: EdgeInsets.all(isNarrow ? 14 : 19),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: severity == AlertSeverity.high && !alert.isReviewed
              ? const Color(0xFFFFDAD6)
              : const Color(0xFFE5EEFF),
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.025),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: isNarrow ? 38 : 44,
            height: isNarrow ? 38 : 44,
            decoration: BoxDecoration(
              color: severity.containerColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              alert.icon,
              size: isNarrow ? 20 : 22,
              color: severity.primaryColor,
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    _buildPill(
                      severity.label,
                      severity.containerColor,
                      severity.onContainerColor,
                    ),
                    _buildPill(
                      alert.categoryLabel,
                      const Color(0xFFEFF4FF),
                      const Color(0xFF495167),
                    ),
                    if (alert.affectedCount > 0)
                      _buildPill(
                        '${alert.affectedCount} ${alert.affectedCountLabel}',
                        const Color(0xFFF1F5F9),
                        const Color(0xFF475569),
                      ),
                    if (alert.isReviewed)
                      _buildPill(
                        'تمت المراجعة',
                        const Color(0xFFD4F8E8),
                        const Color(0xFF006C49),
                      ),
                    if (alert.isDismissed)
                      _buildPill(
                        'تم التجاهل في العرض الحالي',
                        const Color(0xFFE5EEFF),
                        const Color(0xFF495167),
                      ),
                  ],
                ),
                const SizedBox(height: 9),
                Text(
                  alert.title,
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF0B1C30),
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  alert.description,
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: Color(0xFF495167),
                    height: 1.55,
                  ),
                ),
                if (alert.affectedProducts.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    alert.type == 'stock_consistency'
                        ? 'أمثلة المنتجات: ${alert.affectedProducts.take(4).join("، ")}'
                        : alert.affectedProducts.take(4).join("، ") +
                            (alert.affectedCount > 4
                                ? '، و${alert.affectedCount - 4} منتجات أخرى'
                                : ''),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: Color(0xFF64748B),
                      height: 1.45,
                    ),
                  ),
                ],
                const SizedBox(height: 13),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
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
                        isEvidenceExpanded ? 'إخفاء الأدلة' : 'عرض الأدلة والتفاصيل',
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
                          horizontal: 13,
                          vertical: 10,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                    if (!alert.isReviewed && !alert.isDismissed)
                      OutlinedButton.icon(
                        onPressed: onMarkReviewed,
                        icon: const Icon(
                          Icons.check_circle_outline_rounded,
                          size: 15,
                          color: Color(0xFF0B1C30),
                        ),
                        label: const Text(
                          'تمت المراجعة',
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
                    if (!alert.isDismissed)
                      TextButton(
                        onPressed: onDismiss,
                        child: const Text(
                          'إخفاء من العرض الحالي',
                          style: TextStyle(
                            fontSize: 11.5,
                            color: Color(0xFF64748B),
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
    );
  }
}
