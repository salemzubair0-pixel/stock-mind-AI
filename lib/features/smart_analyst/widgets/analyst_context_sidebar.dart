import 'package:flutter/material.dart';
import '../models/smart_analyst_models.dart';
import 'smart_analyst_theme.dart';

/// Contextual Data & System States Panel (Left column in RTL 3-column workspace)
class AnalystContextSidebar extends StatelessWidget {
  final AnalystDataSourceContext contextData;
  final VoidCallback? onRequestMissingData;
  final VoidCallback? onRetryExecution;
  final ValueChanged<String>? onTopicSelected;

  const AnalystContextSidebar({
    super.key,
    required this.contextData,
    this.onRequestMissingData,
    this.onRetryExecution,
    this.onTopicSelected,
  });

  Widget _buildGroundingRule(IconData icon, String title, String description) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: SmartAnalystTheme.primary),
        const SizedBox(width: 7),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: SmartAnalystTheme.onSurface)),
              const SizedBox(height: 2),
              Text(description, style: const TextStyle(fontSize: 10.5, height: 1.35, color: SmartAnalystTheme.onSurfaceVariant)),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        children: [
        // 1. Active Data Source Card
        Container(
          decoration: BoxDecoration(
            color: SmartAnalystTheme.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(16),
            boxShadow: SmartAnalystTheme.cardShadow,
          ),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Row(
                      children: const [
                        Icon(
                          Icons.dataset_outlined,
                          color: SmartAnalystTheme.primary,
                          size: 19,
                        ),
                        SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            'سياق التحليل الحالي',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: SmartAnalystTheme.onSurface,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: contextData.status == 'تم التحليل'
                          ? SmartAnalystTheme.secondary
                          : SmartAnalystTheme.outline,
                      shape: BoxShape.circle,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // File stats container
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: SmartAnalystTheme.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Text(
                            contextData.fileName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontFamily: 'monospace',
                              fontWeight: FontWeight.bold,
                              fontSize: 12.5,
                              color: SmartAnalystTheme.onSurface,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: SmartAnalystTheme.secondaryContainer
                                .withValues(alpha: 0.3),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            contextData.status,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: SmartAnalystTheme.secondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),

                    // Grid stats (2 boxes)
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: SmartAnalystTheme.surfaceContainerLowest,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'الصفوف المفحوصة',
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: SmartAnalystTheme.outline,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  contextData.inspectedRows == null
                                      ? 'غير متاح'
                                      : '${contextData.inspectedRows} صف',
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.bold,
                                    color: SmartAnalystTheme.onSurface,
                                    fontFamily: 'monospace',
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: SmartAnalystTheme.surfaceContainerLowest,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'الأصناف المسجلة',
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: SmartAnalystTheme.outline,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  contextData.registeredItems == null
                                      ? 'غير متاح'
                                      : '${contextData.registeredItems} صنف',
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.bold,
                                    color: SmartAnalystTheme.onSurface,
                                    fontFamily: 'monospace',
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),

                    // Display only quality figures that the backend actually calculates.
                    if (contextData.qualityScore != null) ...[
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Flexible(
                            child: Text('مؤشر جودة البيانات:', style: TextStyle(fontSize: 11, color: SmartAnalystTheme.outline)),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${contextData.qualityScore}% (${contextData.qualityLabel})',
                            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: SmartAnalystTheme.secondary),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: Container(
                          height: 6,
                          color: SmartAnalystTheme.surfaceContainerHigh,
                          child: Align(
                            alignment: Alignment.centerRight,
                            child: FractionallySizedBox(
                              widthFactor: (contextData.qualityScore! / 100.0).clamp(0.0, 1.0),
                              child: Container(color: SmartAnalystTheme.secondary),
                            ),
                          ),
                        ),
                      ),
                    ] else ...[
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Flexible(
                            child: Text('ملاحظات فحوصات الجودة:', style: TextStyle(fontSize: 11, color: SmartAnalystTheme.outline)),
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              contextData.qualityLabel,
                              textAlign: TextAlign.end,
                              style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold, color: SmartAnalystTheme.onSurfaceVariant),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // Quick Topics Pills
              const Text(
                'المحاور المتوفرة بالملف:',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: SmartAnalystTheme.outline,
                  letterSpacing: 0.2,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: contextData.availableTopics.map((topic) {
                  return InkWell(
                    onTap: () => onTopicSelected?.call(topic),
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 9, vertical: 5),
                      decoration: BoxDecoration(
                        color: SmartAnalystTheme.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        topic,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: SmartAnalystTheme.onSurface,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // 2. Explain how answers are grounded; do not display demo metrics.
        Container(
          decoration: BoxDecoration(
            color: SmartAnalystTheme.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(16),
            boxShadow: SmartAnalystTheme.cardShadow,
          ),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: const [
                  Icon(Icons.verified_user_outlined, color: SmartAnalystTheme.primary, size: 18),
                  SizedBox(width: 6),
                  Text(
                    'ضوابط الإجابة',
                    style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.bold, color: SmartAnalystTheme.onSurface),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              _buildGroundingRule(
                Icons.dataset_outlined,
                'الملف الحالي',
                'تُربط كل محادثة بالملف الذي تم تحليله، ولا تختلط بيانات ملف بآخر.',
              ),
              const SizedBox(height: 10),
              _buildGroundingRule(
                Icons.calculate_outlined,
                'الحسابات من بيانات الملف',
                'الأرقام والمؤشرات مأخوذة من بيانات الملف، ولا يتم تخمينها.',
              ),
              const SizedBox(height: 10),
              _buildGroundingRule(
                Icons.info_outline_rounded,
                'عند نقص البيانات',
                'يوضح المحلل ما لا يتوفر في الملف بدل تقديم سبب أو رقم غير مثبت.',
              ),
            ],
          ),
        ),
        ],
      ),
    );
  }
}
