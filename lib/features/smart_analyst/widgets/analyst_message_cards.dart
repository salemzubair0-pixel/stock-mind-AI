import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/smart_analyst_models.dart';
import 'smart_analyst_theme.dart';

/// Message 1: AI Assistant Welcome Card with trust notice and 2x2 suggested questions
class AiWelcomeCard extends StatelessWidget {
  final AnalystChatMessage message;
  final ValueChanged<String>? onSelectQuestion;

  const AiWelcomeCard({
    super.key,
    required this.message,
    this.onSelectQuestion,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: SmartAnalystTheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
        boxShadow: SmartAnalystTheme.cardShadow,
      ),
      padding: const EdgeInsets.all(18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Avatar
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: SmartAnalystTheme.primaryContainer,
              shape: BoxShape.circle,
              boxShadow: SmartAnalystTheme.buttonShadow,
            ),
            child: const Icon(
              Icons.auto_awesome,
              size: 20,
              color: SmartAnalystTheme.onPrimary,
            ),
          ),
          const SizedBox(width: 14),

          // Body
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 8,
                        runSpacing: 4,
                        children: [
                          Text(
                            message.senderName,
                            style: const TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.bold,
                              color: SmartAnalystTheme.onSurface,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: SmartAnalystTheme.primary
                                  .withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Text(
                              'المساعد الكمي المعتمد',
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w600,
                                color: SmartAnalystTheme.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      message.timestamp,
                      style: const TextStyle(
                        fontSize: 11,
                        color: SmartAnalystTheme.outline,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                // Main greeting
                Text(
                  message.text,
                  style: const TextStyle(
                    fontSize: 13,
                    color: SmartAnalystTheme.onSurfaceVariant,
                    height: 1.55,
                  ),
                ),

                // Trust Notice
                if (message.trustNotice != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: SmartAnalystTheme.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.verified_user_outlined,
                          size: 19,
                          color: SmartAnalystTheme.primary,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text.rich(
                            TextSpan(
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: SmartAnalystTheme.onSurfaceVariant,
                                height: 1.45,
                                fontFamily: 'Cairo',
                              ),
                              children: [
                                const TextSpan(
                                  text: 'إقرار الشفافية الإحصائية: ',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: SmartAnalystTheme.onSurface,
                                  ),
                                ),
                                TextSpan(
                                  text: message.trustNotice!,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                // Suggested Questions Grid (2x2)
                if (message.suggestedQuestions != null &&
                    message.suggestedQuestions!.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  const Text(
                    'أسئلة استرشادية مقترحة بناءً على الملف الحالي:',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: SmartAnalystTheme.outline,
                      letterSpacing: 0.2,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: message.suggestedQuestions!.map((q) {
                      return _buildQuestionButton(q);
                    }).toList(),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuestionButton(AnalystSuggestedQuestion q) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => onSelectQuestion?.call(q.text),
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: SmartAnalystTheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: SmartAnalystTheme.primary.withValues(alpha: 0.15),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                q.icon,
                size: 15,
                color: q.iconColor,
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  q.text,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: SmartAnalystTheme.onSurface,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Message 2: User Prompt bubble
class UserMessageBubble extends StatelessWidget {
  final AnalystChatMessage message;

  const UserMessageBubble({
    super.key,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // User avatar
        Container(
          width: 38,
          height: 38,
          decoration: const BoxDecoration(
            color: SmartAnalystTheme.surfaceContainerHigh,
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.person,
            size: 20,
            color: SmartAnalystTheme.onSurface,
          ),
        ),
        const SizedBox(width: 12),

        // Bubble and header
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    message.senderName,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: SmartAnalystTheme.onSurface,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    message.timestamp,
                    style: const TextStyle(
                      fontSize: 11,
                      color: SmartAnalystTheme.outline,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: SmartAnalystTheme.surfaceContainerHigh,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(16),
                    bottomLeft: Radius.circular(16),
                    bottomRight: Radius.circular(16),
                    topRight: Radius.circular(2),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.02),
                      blurRadius: 4,
                      offset: const Offset(0, 1),
                    ),
                  ],
                ),
                child: Text(
                  message.text,
                  style: const TextStyle(
                    fontSize: 13.5,
                    color: SmartAnalystTheme.onSurface,
                    height: 1.5,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Message 3: AI Analytical Deep Response Card
class AiAnalyticalResponseCard extends StatefulWidget {
  final AnalystChatMessage message;
  final VoidCallback? onShowChart;
  final VoidCallback? onShowDataTable;
  final VoidCallback? onCopy;
  final VoidCallback? onShowSql;
  final ValueChanged<bool>? onFeedback;

  const AiAnalyticalResponseCard({
    super.key,
    required this.message,
    this.onShowChart,
    this.onShowDataTable,
    this.onCopy,
    this.onShowSql,
    this.onFeedback,
  });

  @override
  State<AiAnalyticalResponseCard> createState() =>
      _AiAnalyticalResponseCardState();
}

class _AiAnalyticalResponseCardState extends State<AiAnalyticalResponseCard> {
  bool _isTraceExpanded = false;
  bool? _userFeedback;

  @override
  void initState() {
    super.initState();
    _userFeedback = widget.message.isHelpful;
  }

  @override
  Widget build(BuildContext context) {
    final msg = widget.message;
    final evidence = msg.evidenceComparison;

    return Container(
      decoration: BoxDecoration(
        color: SmartAnalystTheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
        boxShadow: SmartAnalystTheme.cardShadow,
      ),
      padding: const EdgeInsets.all(18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Avatar
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: SmartAnalystTheme.primaryContainer,
              shape: BoxShape.circle,
              boxShadow: SmartAnalystTheme.buttonShadow,
            ),
            child: const Icon(
              Icons.insights_rounded,
              size: 20,
              color: SmartAnalystTheme.onPrimary,
            ),
          ),
          const SizedBox(width: 14),

          // Main content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 8,
                        runSpacing: 4,
                        children: [
                          Text(
                            msg.senderName,
                            style: const TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.bold,
                              color: SmartAnalystTheme.onSurface,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: SmartAnalystTheme.secondaryContainer
                                  .withValues(alpha: 0.4),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: const [
                                Icon(
                                  Icons.verified_rounded,
                                  size: 13,
                                  color: SmartAnalystTheme.onSecondaryContainer,
                                ),
                                SizedBox(width: 4),
                                Text(
                                  'مبني على بيانات موثقة',
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.bold,
                                    color:
                                        SmartAnalystTheme.onSecondaryContainer,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      msg.timestamp,
                      style: const TextStyle(
                        fontSize: 11,
                        color: SmartAnalystTheme.outline,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // Primary Finding Text
                Text(
                  msg.text,
                  style: const TextStyle(
                    fontSize: 13,
                    color: SmartAnalystTheme.onSurface,
                    height: 1.55,
                  ),
                ),

                // Structured Evidence Box
                if (evidence != null) ...[
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: SmartAnalystTheme.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Evidence Box Header
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Row(
                                children: const [
                                  Icon(
                                    Icons.query_stats_rounded,
                                    size: 19,
                                    color: SmartAnalystTheme.primary,
                                  ),
                                  SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      'ما الذي تُظهره البيانات الإحصائية؟',
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.bold,
                                        color: SmartAnalystTheme.onSurface,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Text(
                              'مقارنة فترتي الرصد (30 يومًا)',
                              style: TextStyle(
                                fontSize: 10.5,
                                color: SmartAnalystTheme.outline,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        // 3 Metric Cards Grid
                        LayoutBuilder(
                          builder: (context, constraints) {
                            final isNarrow = constraints.maxWidth < 540;
                            if (isNarrow) {
                              return Column(
                                children: [
                                  _buildPeriodMetricCard(
                                    title: evidence.previousPeriod.label,
                                    revenue: evidence.previousPeriod.revenue,
                                    units: evidence.previousPeriod.unitsSold,
                                  ),
                                  const SizedBox(height: 8),
                                  _buildPeriodMetricCard(
                                    title: evidence.currentPeriod.label,
                                    revenue: evidence.currentPeriod.revenue,
                                    units: evidence.currentPeriod.unitsSold,
                                  ),
                                  const SizedBox(height: 8),
                                  _buildPeriodMetricCard(
                                    title: 'صافي الفارق الكمي',
                                    revenue: evidence.diffRevenue,
                                    units: evidence.diffPercentage,
                                    isNegative: true,
                                  ),
                                ],
                              );
                            }
                            return Row(
                              children: [
                                Expanded(
                                  child: _buildPeriodMetricCard(
                                    title: evidence.previousPeriod.label,
                                    revenue: evidence.previousPeriod.revenue,
                                    units: evidence.previousPeriod.unitsSold,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: _buildPeriodMetricCard(
                                    title: evidence.currentPeriod.label,
                                    revenue: evidence.currentPeriod.revenue,
                                    units: evidence.currentPeriod.unitsSold,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: _buildPeriodMetricCard(
                                    title: 'صافي الفارق الكمي',
                                    revenue: evidence.diffRevenue,
                                    units: evidence.diffPercentage,
                                    isNegative: true,
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                        const SizedBox(height: 12),

                        // Inline Comparison Visual Bar
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: SmartAnalystTheme.surfaceContainerLowest,
                            borderRadius: BorderRadius.circular(10),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.02),
                                blurRadius: 4,
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Wrap(
                                alignment: WrapAlignment.spaceBetween,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                spacing: 8,
                                runSpacing: 4,
                                children: [
                                  const Text(
                                    'مخطط المقارنة الشهرية للمبيعات:',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: SmartAnalystTheme.onSurfaceVariant,
                                    ),
                                  ),
                                  Text(
                                    evidence.revenueGap,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: SmartAnalystTheme.primary,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),

                              // Bar 1: August (Reference 100%)
                              Wrap(
                                alignment: WrapAlignment.spaceBetween,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                spacing: 8,
                                runSpacing: 2,
                                children: [
                                  Text(
                                    evidence.previousPeriod.label,
                                    style: const TextStyle(
                                      fontSize: 10.5,
                                      color: SmartAnalystTheme.onSurface,
                                    ),
                                  ),
                                  Text(
                                    '${evidence.previousPeriod.revenue} (100%)',
                                    style: const TextStyle(
                                      fontSize: 10.5,
                                      fontFamily: 'monospace',
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(6),
                                child: Container(
                                  height: 8,
                                  color: SmartAnalystTheme.surfaceContainerHigh,
                                  child: Align(
                                    alignment: Alignment.centerRight,
                                    child: FractionallySizedBox(
                                      widthFactor: 1.0,
                                      child: Container(
                                        color: SmartAnalystTheme.primary,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),

                              // Bar 2: September (Down 85.8%)
                              Wrap(
                                alignment: WrapAlignment.spaceBetween,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                spacing: 8,
                                runSpacing: 2,
                                children: [
                                  Text(
                                    evidence.currentPeriod.label,
                                    style: const TextStyle(
                                      fontSize: 10.5,
                                      color: SmartAnalystTheme.onSurface,
                                    ),
                                  ),
                                  Text(
                                    '${evidence.currentPeriod.revenue} (${evidence.currentPeriodPercentage}%)',
                                    style: const TextStyle(
                                      fontSize: 10.5,
                                      fontFamily: 'monospace',
                                      fontWeight: FontWeight.bold,
                                      color: SmartAnalystTheme.error,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(6),
                                child: Container(
                                  height: 8,
                                  color: SmartAnalystTheme.surfaceContainerHigh,
                                  child: Align(
                                    alignment: Alignment.centerRight,
                                    child: FractionallySizedBox(
                                      widthFactor:
                                          evidence.currentPeriodPercentage /
                                              100.0,
                                      child: Container(
                                        color: SmartAnalystTheme.error
                                            .withValues(alpha: 0.8),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),

                        // Action Buttons (Bar Chart & Data Table)
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            InkWell(
                              onTap: widget.onShowChart,
                              borderRadius: BorderRadius.circular(8),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 6),
                                decoration: BoxDecoration(
                                  color: SmartAnalystTheme
                                      .surfaceContainerHighest,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: const [
                                    Icon(
                                      Icons.bar_chart_rounded,
                                      size: 15,
                                      color: SmartAnalystTheme.primary,
                                    ),
                                    SizedBox(width: 5),
                                    Text(
                                      'عرض الرسم البياني التفصيلي',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                        color: SmartAnalystTheme.onSurface,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            InkWell(
                              onTap: widget.onShowDataTable,
                              borderRadius: BorderRadius.circular(8),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 6),
                                decoration: BoxDecoration(
                                  color: SmartAnalystTheme
                                      .surfaceContainerHighest,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: const [
                                    Icon(
                                      Icons.table_view_rounded,
                                      size: 15,
                                      color: SmartAnalystTheme.secondary,
                                    ),
                                    SizedBox(width: 5),
                                    Text(
                                      'فتح جدول المعاملات المفروز',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                        color: SmartAnalystTheme.onSurface,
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
                ],

                // Transparency Note ("حدود التحليل والنزاهة الإحصائية")
                if (msg.transparencyNote != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: SmartAnalystTheme.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.info_outline_rounded,
                          size: 18,
                          color: SmartAnalystTheme.outline,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text.rich(
                            TextSpan(
                              style: const TextStyle(
                                fontSize: 11,
                                color: SmartAnalystTheme.onSurfaceVariant,
                                height: 1.45,
                                fontFamily: 'Cairo',
                              ),
                              children: [
                                const TextSpan(
                                  text: 'حدود التحليل والنزاهة الإحصائية: ',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: SmartAnalystTheme.onSurface,
                                  ),
                                ),
                                TextSpan(
                                  text: msg.transparencyNote!,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                // Recommended Action ("الإجراء الاستراتيجي المقترح")
                if (msg.recommendedAction != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: SmartAnalystTheme.primary.withValues(alpha: 0.06),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: SmartAnalystTheme.primary.withValues(alpha: 0.15),
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.lightbulb_outline_rounded,
                          size: 20,
                          color: SmartAnalystTheme.primary,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'الإجراء الاستراتيجي المقترح:',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.bold,
                                  color: SmartAnalystTheme.primary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                msg.recommendedAction!,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: SmartAnalystTheme.onSurface,
                                  height: 1.45,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                // Metadata Trace Drawer ("مصدر التوثيق التحليلي")
                if (msg.metadataTrace != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: SmartAnalystTheme.surfaceContainerLow
                          .withValues(alpha: 0.7),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        InkWell(
                          onTap: () {
                            setState(() {
                              _isTraceExpanded = !_isTraceExpanded;
                            });
                          },
                          child: Row(
                            children: [
                              const Icon(
                                Icons.fingerprint_rounded,
                                size: 16,
                                color: SmartAnalystTheme.primary,
                              ),
                              const SizedBox(width: 6),
                              const Expanded(
                                child: Text(
                                  'مصدر التوثيق التحليلي (Metadata Trace):',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: SmartAnalystTheme.onSurface,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'معرّف: ${msg.metadataTrace!.traceId}',
                                style: const TextStyle(
                                  fontSize: 10,
                                  fontFamily: 'monospace',
                                  color: SmartAnalystTheme.outline,
                                ),
                              ),
                              Icon(
                                _isTraceExpanded
                                    ? Icons.expand_less
                                    : Icons.expand_more,
                                size: 16,
                                color: SmartAnalystTheme.outline,
                              ),
                            ],
                          ),
                        ),
                        if (_isTraceExpanded) ...[
                          const SizedBox(height: 8),
                          Text(
                            '• الملف: ${msg.metadataTrace!.fileName} (ورقة: ${msg.metadataTrace!.sheetName})',
                            style: const TextStyle(
                              fontSize: 10.5,
                              color: SmartAnalystTheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '• المؤشر المعتمد: ${msg.metadataTrace!.metricFormula}',
                            style: const TextStyle(
                              fontSize: 10.5,
                              color: SmartAnalystTheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '• الأعمدة المستخدمة: ${msg.metadataTrace!.columnsUsed.join(', ')}',
                            style: const TextStyle(
                              fontSize: 10.5,
                              fontFamily: 'monospace',
                              color: SmartAnalystTheme.outline,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],

                // Action Footer
                const SizedBox(height: 12),
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        InkWell(
                          onTap: () {
                            Clipboard.setData(ClipboardData(text: msg.text));
                            widget.onCopy?.call();
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: const Text('تم نسخ الإجابة إلى الحافظة'),
                                behavior: SnackBarBehavior.floating,
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8)),
                                backgroundColor: SmartAnalystTheme.primary,
                              ),
                            );
                          },
                          borderRadius: BorderRadius.circular(6),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: SmartAnalystTheme.surfaceContainerLow,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: const [
                                Icon(Icons.content_copy_rounded,
                                    size: 14, color: SmartAnalystTheme.outline),
                                SizedBox(width: 4),
                                Text(
                                  'نسخ الإجابة',
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    color: SmartAnalystTheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        InkWell(
                          onTap: widget.onShowSql,
                          borderRadius: BorderRadius.circular(6),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: SmartAnalystTheme.surfaceContainerLow,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: const [
                                Icon(Icons.code_rounded,
                                    size: 14, color: SmartAnalystTheme.outline),
                                SizedBox(width: 4),
                                Text(
                                  'استعراض استعلام SQL',
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    color: SmartAnalystTheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),

                    // Thumbs up / down
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'هل الإجابة دقيقة؟',
                          style: TextStyle(
                            fontSize: 10.5,
                            color: SmartAnalystTheme.outline,
                          ),
                        ),
                        const SizedBox(width: 6),
                        IconButton(
                          icon: Icon(
                            _userFeedback == true
                                ? Icons.thumb_up
                                : Icons.thumb_up_outlined,
                            size: 16,
                            color: _userFeedback == true
                                ? SmartAnalystTheme.secondary
                                : SmartAnalystTheme.outline,
                          ),
                          onPressed: () {
                            setState(() {
                              _userFeedback = true;
                            });
                            widget.onFeedback?.call(true);
                          },
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                        const SizedBox(width: 6),
                        IconButton(
                          icon: Icon(
                            _userFeedback == false
                                ? Icons.thumb_down
                                : Icons.thumb_down_outlined,
                            size: 16,
                            color: _userFeedback == false
                                ? SmartAnalystTheme.error
                                : SmartAnalystTheme.outline,
                          ),
                          onPressed: () {
                            setState(() {
                              _userFeedback = false;
                            });
                            widget.onFeedback?.call(false);
                          },
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                      ],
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

  Widget _buildPeriodMetricCard({
    required String title,
    required String revenue,
    required String units,
    bool isNegative = false,
  }) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: SmartAnalystTheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 3,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 10,
              color: isNegative
                  ? SmartAnalystTheme.error
                  : SmartAnalystTheme.outline,
              fontWeight: isNegative ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          const SizedBox(height: 3),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerRight,
            child: Text(
              revenue,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: isNegative
                    ? SmartAnalystTheme.error
                    : SmartAnalystTheme.onSurface,
                fontFamily: 'monospace',
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            units,
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: isNegative ? FontWeight.bold : FontWeight.normal,
              color: isNegative
                  ? SmartAnalystTheme.error
                  : SmartAnalystTheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

/// Message 4: AI Streaming Indicator with spinning animation
class AiStreamingIndicatorCard extends StatefulWidget {
  const AiStreamingIndicatorCard({super.key});

  @override
  State<AiStreamingIndicatorCard> createState() =>
      _AiStreamingIndicatorCardState();
}

class _AiStreamingIndicatorCardState extends State<AiStreamingIndicatorCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: SmartAnalystTheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: SmartAnalystTheme.primary.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: RotationTransition(
              turns: _controller,
              child: const Icon(
                Icons.sync,
                size: 17,
                color: SmartAnalystTheme.primary,
              ),
            ),
          ),
          const SizedBox(width: 10),
          const Expanded(
            child: Text(
              'جارٍ تحليل المتغيرات وتوليد التوصيات البديلة...',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: SmartAnalystTheme.primary,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 8),
          const Text(
            'زمن الحساب المتوقع: 1.2 ثانية',
            style: TextStyle(
              fontSize: 10.5,
              color: SmartAnalystTheme.outline,
            ),
          ),
        ],
      ),
    );
  }
}
