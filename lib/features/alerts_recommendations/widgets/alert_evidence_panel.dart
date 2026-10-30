import 'package:flutter/material.dart';
import '../models/alerts_recommendations_models.dart';

class AlertEvidencePanel extends StatelessWidget {
  final String title;
  final String subtitle;
  final AlertEvidence evidence;
  final VoidCallback? onClose;

  const AlertEvidencePanel({
    super.key,
    this.title = 'لوحة تفاصيل الدليل التحليلي الموسع',
    this.subtitle = 'فحص عميق: تنبيه انخفاض مبيعات كريم الترطيب الليلي (SKU-7720)',
    required this.evidence,
    this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, panelConstraints) {
        final isCompact = panelConstraints.maxWidth < 520;
        final panelPadding = isCompact ? const EdgeInsets.all(12) : const EdgeInsets.all(20);

        return Container(
          padding: panelPadding,
          decoration: BoxDecoration(
            color: const Color(0xFFEFF4FF), // surface-container-low
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFDCE9FF), width: 1),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Row
              if (isCompact) ...[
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
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  title,
                                  style: const TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF0B1C30),
                                  ),
                                ),
                              ),
                              if (onClose != null)
                                IconButton(
                                  onPressed: onClose,
                                  icon: const Icon(Icons.close_rounded, size: 18),
                                  color: const Color(0xFF6E7977),
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(),
                                ),
                            ],
                          ),
                          const SizedBox(height: 3),
                          Text(
                            subtitle,
                            style: const TextStyle(
                              fontSize: 11,
                              color: Color(0xFF495167),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 9, vertical: 3),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              border:
                                  Border.all(color: const Color(0xFFDCE9FF)),
                            ),
                            child: const Text(
                              'دليل إحصائي معتمد',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF005C55),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ] else ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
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
                          const SizedBox(width: 12),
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
                                const SizedBox(height: 2),
                                Text(
                                  subtitle,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: Color(0xFF495167),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: const Color(0xFFDCE9FF)),
                      ),
                      child: const Text(
                        'دليل إحصائي معتمد',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF005C55),
                        ),
                      ),
                    ),
                    if (onClose != null) ...[
                      const SizedBox(width: 6),
                      IconButton(
                        onPressed: onClose,
                        icon: const Icon(Icons.close_rounded, size: 18),
                        color: const Color(0xFF6E7977),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                    ],
                  ],
                ),
              ],
              const SizedBox(height: 16),

              // Point 1 & Point 2 (Side by side on wide, stacked on mobile)
              LayoutBuilder(
                builder: (context, constraints) {
                  final isWide = constraints.maxWidth > 580;

                  if (isWide) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: _buildEvidenceBox(
                            icon: Icons.visibility_outlined,
                            iconColor: const Color(0xFF005C55),
                            title: '1. ماذا لاحظ النظام؟',
                            body: evidence.whatSystemNoticed,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildEvidenceBox(
                            icon: Icons.bolt_outlined,
                            iconColor: const Color(0xFF005C55),
                            title: '2. لماذا ظهر التنبيه؟',
                            body: evidence.whyTriggered,
                          ),
                        ),
                      ],
                    );
                  } else {
                    return Column(
                      children: [
                        _buildEvidenceBox(
                          icon: Icons.visibility_outlined,
                          iconColor: const Color(0xFF005C55),
                          title: '1. ماذا لاحظ النظام؟',
                          body: evidence.whatSystemNoticed,
                        ),
                        const SizedBox(height: 12),
                        _buildEvidenceBox(
                          icon: Icons.bolt_outlined,
                          iconColor: const Color(0xFF005C55),
                          title: '2. لماذا ظهر التنبيه؟',
                          body: evidence.whyTriggered,
                        ),
                      ],
                    );
                  }
                },
              ),
              const SizedBox(height: 14),

          // Point 3: Data Table Box
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFE5EEFF)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LayoutBuilder(
                  builder: (context, headerConstraints) {
                    final isSmall = headerConstraints.maxWidth < 460;
                    if (isSmall) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: const [
                              Icon(
                                Icons.analytics_outlined,
                                size: 17,
                                color: Color(0xFF005C55),
                              ),
                              SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  '3. ما البيانات التي تدعم هذه الملاحظة؟ (سجل المقارنة الزمنية)',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF0B1C30),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            evidence.comparisonPeriod ?? 'فترة المقارنة: 30 يوماً',
                            style: const TextStyle(
                              fontSize: 11,
                              color: Color(0xFF6E7977),
                            ),
                          ),
                        ],
                      );
                    } else {
                      return Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Row(
                              children: const [
                                Icon(
                                  Icons.analytics_outlined,
                                  size: 17,
                                  color: Color(0xFF005C55),
                                ),
                                SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    '3. ما البيانات التي تدعم هذه الملاحظة؟ (سجل المقارنة الزمنية)',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF0B1C30),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            evidence.comparisonPeriod ?? 'فترة المقارنة: 30 يوماً',
                            style: const TextStyle(
                              fontSize: 11,
                              color: Color(0xFF6E7977),
                            ),
                          ),
                        ],
                      );
                    }
                  },
                ),
                const SizedBox(height: 12),

                // Table
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minWidth: 500),
                      child: Table(
                        columnWidths: const {
                          0: FlexColumnWidth(2.5),
                          1: FlexColumnWidth(2.0),
                          2: FlexColumnWidth(2.0),
                          3: FlexColumnWidth(2.5),
                        },
                        defaultVerticalAlignment:
                            TableCellVerticalAlignment.middle,
                        children: [
                          // Table Header
                          TableRow(
                            decoration: const BoxDecoration(
                              color: Color(0xFFEFF4FF),
                            ),
                            children: const [
                              Padding(
                                padding: EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 10),
                                child: Text(
                                  'المؤشر التحليلي',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF495167),
                                  ),
                                ),
                              ),
                              Padding(
                                padding: EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 10),
                                child: Text(
                                  'الفترة المرجعية السابقة',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF495167),
                                  ),
                                ),
                              ),
                              Padding(
                                padding: EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 10),
                                child: Text(
                                  'الفترة الحالية (المرصودة)',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF495167),
                                  ),
                                ),
                              ),
                              Padding(
                                padding: EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 10),
                                child: Text(
                                  'الفارق والتغير (%)',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF495167),
                                  ),
                                ),
                              ),
                            ],
                          ),

                          // Table Rows
                          for (final row in evidence.tableRows)
                            TableRow(
                              decoration: const BoxDecoration(
                                border: Border(
                                  bottom: BorderSide(
                                    color: Color(0xFFE5EEFF),
                                    width: 1,
                                  ),
                                ),
                              ),
                              children: [
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 10),
                                  child: Text(
                                    row.metricName,
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF0B1C30),
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 10),
                                  child: Text(
                                    row.previousPeriod,
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      color: Color(0xFF64748B),
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 10),
                                  child: Text(
                                    row.currentPeriod,
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF0B1C30),
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 10),
                                  child: Text(
                                    row.difference,
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.bold,
                                      color: row.isNegative
                                          ? const Color(0xFFBA1A1A)
                                          : const Color(0xFF006C49),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Point 4 & Point 5 (Side by side on wide, stacked on mobile)
          LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth > 580;

              if (isWide) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _buildEvidenceBox(
                        icon: Icons.verified_user_outlined,
                        iconColor: const Color(0xFF495167),
                        title: '4. حدود التحليل الموضوعية',
                        body: evidence.analyticalBounds,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildEvidenceBox(
                        icon: Icons.task_alt_rounded,
                        iconColor: const Color(0xFF006C49),
                        title: '5. الإجراء المقترح الموصى به',
                        body: evidence.suggestedAction,
                      ),
                    ),
                  ],
                );
              } else {
                return Column(
                  children: [
                    _buildEvidenceBox(
                      icon: Icons.verified_user_outlined,
                      iconColor: const Color(0xFF495167),
                      title: '4. حدود التحليل الموضوعية',
                      body: evidence.analyticalBounds,
                    ),
                    const SizedBox(height: 12),
                    _buildEvidenceBox(
                      icon: Icons.task_alt_rounded,
                      iconColor: const Color(0xFF006C49),
                      title: '5. الإجراء المقترح الموصى به',
                      body: evidence.suggestedAction,
                    ),
                  ],
                );
              }
            },
          ),
        ],
      ),
    );
  },
);
  }

  Widget _buildEvidenceBox({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String body,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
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
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: iconColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            body,
            style: const TextStyle(
              fontSize: 11.5,
              color: Color(0xFF3E4947),
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
