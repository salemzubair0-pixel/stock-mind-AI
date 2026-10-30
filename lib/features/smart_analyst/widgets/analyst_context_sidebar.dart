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
                    decoration: const BoxDecoration(
                      color: SmartAnalystTheme.secondary,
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
                                  '${contextData.inspectedRows} صف',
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
                                  '${contextData.registeredItems} صنف',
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

                    // Quality Row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Flexible(
                          child: Text(
                            'مؤشر جودة البيانات:',
                            style: TextStyle(
                              fontSize: 11,
                              color: SmartAnalystTheme.outline,
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${contextData.qualityScore}% (${contextData.qualityLabel})',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: SmartAnalystTheme.secondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),

                    // Quality Progress Bar
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: Container(
                        height: 6,
                        color: SmartAnalystTheme.surfaceContainerHigh,
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: FractionallySizedBox(
                            widthFactor: contextData.qualityScore / 100.0,
                            child: Container(
                              color: SmartAnalystTheme.secondary,
                            ),
                          ),
                        ),
                      ),
                    ),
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

        // 2. UX States Showcase / Interactive Validation Preview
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
                            Icons.troubleshoot_outlined,
                            color: SmartAnalystTheme.outline,
                            size: 18,
                          ),
                          SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              'أنماط الاستجابة المعيارية',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 13.5,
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
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: SmartAnalystTheme.surfaceContainerHigh,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text(
                        'حالات النظام',
                        style: TextStyle(
                          fontSize: 10,
                          color: SmartAnalystTheme.outline,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                const Text(
                  'يعتمد المحلل الذكي أطر معالجة صارمة تضمن عدم تقديم تخمينات غير مدعومة بالبيانات:',
                  style: TextStyle(
                    fontSize: 11,
                    color: SmartAnalystTheme.onSurfaceVariant,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 10),

                // State 1: Insufficient Data Example
                Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: SmartAnalystTheme.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: const [
                                  Icon(
                                    Icons.help_center_outlined,
                                    size: 16,
                                    color: SmartAnalystTheme.outline,
                                  ),
                                  SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      'حالة نقص البيانات (Insufficient Data)',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                        color: SmartAnalystTheme.onSurface,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              const Text(
                                '"لا تتوفر معلومات كافية للإجابة عن هذا السؤال بدقة؛ حيث يفتقر الملف لعمود التكلفة الإضافية وحملات الخصم."',
                                style: TextStyle(
                                  fontSize: 10.5,
                                  color: SmartAnalystTheme.onSurfaceVariant,
                                  height: 1.3,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Wrap(
                                alignment: WrapAlignment.spaceBetween,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                runSpacing: 4,
                                children: [
                                  const Text(
                                    'Status: 422_MISSING_COL',
                                    style: TextStyle(
                                      fontFamily: 'monospace',
                                      fontSize: 9.5,
                                      color: SmartAnalystTheme.outline,
                                    ),
                                  ),
                                  InkWell(
                                    onTap: onRequestMissingData,
                                    child: const Text(
                                      'طلب تكميل البيانات',
                                      style: TextStyle(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w600,
                                        color: SmartAnalystTheme.primary,
                                        decoration: TextDecoration.underline,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),

                        // State 2: Error Recovery State
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: SmartAnalystTheme.errorContainer
                                .withValues(alpha: 0.35),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: const [
                                  Icon(
                                    Icons.error_outline_rounded,
                                    size: 16,
                                    color: SmartAnalystTheme.error,
                                  ),
                                  SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      'حالة استرداد الخطأ (Execution Fault)',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                        color: SmartAnalystTheme.error,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              const Text(
                                '"تعذر استخراج المتوسطات الموزونة؛ حدث تعارض في ترميز الحقول الزمنية أثناء المعالجة المتوازية."',
                                style: TextStyle(
                                  fontSize: 10.5,
                                  color: SmartAnalystTheme.onSurfaceVariant,
                                  height: 1.3,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Wrap(
                                alignment: WrapAlignment.spaceBetween,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                runSpacing: 4,
                                children: [
                                  const Text(
                                    'Error: PARSER_MISMATCH',
                                    style: TextStyle(
                                      fontFamily: 'monospace',
                                      fontSize: 9.5,
                                      color: SmartAnalystTheme.error,
                                    ),
                                  ),
                                  InkWell(
                                    onTap: onRetryExecution,
                                    borderRadius: BorderRadius.circular(4),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: SmartAnalystTheme
                                            .surfaceContainerLowest,
                                        borderRadius: BorderRadius.circular(4),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black
                                                .withValues(alpha: 0.03),
                                            blurRadius: 3,
                                          ),
                                        ],
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: const [
                                          Icon(
                                            Icons.refresh,
                                            size: 12,
                                            color: SmartAnalystTheme.error,
                                          ),
                                          SizedBox(width: 3),
                                          Text(
                                            'إعادة المحاولة',
                                            style: TextStyle(
                                              fontSize: 10,
                                              fontWeight: FontWeight.bold,
                                              color: SmartAnalystTheme.error,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                const SizedBox(height: 8),

                // State 3: Grounded Confidence Score Metric
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: SmartAnalystTheme.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: const [
                          Flexible(
                            child: Text(
                              'معيار دقة الاستدلال (Hallucination Guard)',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: SmartAnalystTheme.onSurface,
                              ),
                            ),
                          ),
                          SizedBox(width: 4),
                          Text(
                            '0.00% زيف',
                            style: TextStyle(
                              fontSize: 10.5,
                              fontFamily: 'monospace',
                              fontWeight: FontWeight.bold,
                              color: SmartAnalystTheme.secondary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: const [
                          Icon(
                            Icons.verified_user_outlined,
                            size: 14,
                            color: SmartAnalystTheme.secondary,
                          ),
                          SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              'الاستنتاجات مقيدة كليًا بالمصفوفات الرياضية المدخلة',
                              style: TextStyle(
                                fontSize: 10,
                                color: SmartAnalystTheme.onSurfaceVariant,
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
        ],
      ),
    );
  }
}
