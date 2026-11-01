import 'package:flutter/material.dart';
import '../models/alerts_recommendations_models.dart';

class AlertEvidencePanel extends StatelessWidget {
  final String title;
  final String subtitle;
  final AlertEvidence evidence;
  final VoidCallback? onClose;

  const AlertEvidencePanel({
    super.key,
    this.title = 'تفاصيل نتيجة الفحص',
    this.subtitle = '',
    required this.evidence,
    this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFEFF4FF),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFDCE9FF)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: const Color(0xFF005C55),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.manage_search_rounded,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0B1C30),
                      ),
                    ),
                    if (subtitle.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: Color(0xFF495167),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (onClose != null)
                IconButton(
                  onPressed: onClose,
                  tooltip: 'إغلاق التفاصيل',
                  icon: const Icon(Icons.close_rounded, size: 18),
                  color: const Color(0xFF64748B),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                ),
            ],
          ),
          const SizedBox(height: 14),
          _EvidenceTextSection(
            icon: Icons.visibility_outlined,
            title: 'ماذا لاحظ النظام؟',
            body: evidence.whatSystemNoticed,
          ),
          const SizedBox(height: 10),
          _EvidenceTextSection(
            icon: Icons.rule_outlined,
            title: 'كيف وصل إلى النتيجة؟',
            body: evidence.whyTriggered,
          ),
          if (evidence.details.isNotEmpty) ...[
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE5EEFF)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'الأرقام والسجلات الداعمة',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF0B1C30),
                    ),
                  ),
                  const SizedBox(height: 8),
                  for (var index = 0; index < evidence.details.length; index++) ...[
                    if (index > 0)
                      const Divider(height: 12, color: Color(0xFFEFF4FF)),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 4,
                          child: Text(
                            evidence.details[index].label,
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF495167),
                              height: 1.45,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          flex: 6,
                          child: Text(
                            evidence.details[index].value,
                            textAlign: TextAlign.start,
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: Color(0xFF0B1C30),
                              height: 1.45,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
          const SizedBox(height: 10),
          _EvidenceTextSection(
            icon: Icons.shield_outlined,
            title: 'حدود التحليل',
            body: evidence.analyticalBounds,
            iconColor: const Color(0xFF8A5200),
          ),
          const SizedBox(height: 10),
          _EvidenceTextSection(
            icon: Icons.task_alt_rounded,
            title: 'ما الذي يمكن مراجعته؟',
            body: evidence.suggestedAction,
            iconColor: const Color(0xFF006C49),
          ),
        ],
      ),
    );
  }
}

class _EvidenceTextSection extends StatelessWidget {
  final IconData icon;
  final String title;
  final String body;
  final Color iconColor;

  const _EvidenceTextSection({
    required this.icon,
    required this.title,
    required this.body,
    this.iconColor = const Color(0xFF005C55),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5EEFF)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: iconColor),
              const SizedBox(width: 7),
              Text(
                title,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.bold,
                  color: iconColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          Text(
            body,
            style: const TextStyle(
              fontSize: 11.5,
              color: Color(0xFF3E4947),
              height: 1.55,
            ),
          ),
        ],
      ),
    );
  }
}
