import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class AnalysisProgressCard extends StatelessWidget {
  final String fileName;
  final String fileSizeFormatted;
  final double progress; // 0.0 to 1.0
  final int activeStepIndex; // 0 to 3
  final VoidCallback onCancel;

  const AnalysisProgressCard({
    super.key,
    required this.fileName,
    required this.fileSizeFormatted,
    required this.progress,
    required this.activeStepIndex,
    required this.onCancel,
  });

  static const List<String> steps = [
    'قراءة وفك تشفير بنية الملف الثنائية',
    'فحص الجداول واكتشاف وتصنيف أنواع الأعمدة',
    'احتساب الإحصائيات والتحليلات ونقاء البيانات',
    'توليد الرؤى الاستثمارية عبر محرك الذكاء الاصطناعي',
  ];

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isMobile = width < 768;
    final pct = (progress * 100).clamp(0, 100).toInt();

    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(maxWidth: 720),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppTheme.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 20 : 36,
        vertical: isMobile ? 24 : 36,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // File header pill
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppTheme.background,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.border),
            ),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppTheme.primaryBg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.table_chart_outlined, color: AppTheme.primaryDark, size: 24),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        fileName,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textPrimary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'الحجم: $fileSizeFormatted • جاري المعالجة الفورية',
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppTheme.infoBg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '$pct%',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primaryDark,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Animated progress bar
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 10,
              backgroundColor: AppTheme.background,
              valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.accent),
            ),
          ),

          const SizedBox(height: 28),

          // Steps list
          const Text(
            'مراحل المعالجة والتحليل:',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 12),

          for (int i = 0; i < steps.length; i++) ...[
            _buildStepRow(
              index: i,
              title: steps[i],
              isDone: activeStepIndex > i,
              isCurrent: activeStepIndex == i,
            ),
            if (i < steps.length - 1) const SizedBox(height: 10),
          ],

          const SizedBox(height: 28),

          // Cancel button
          Center(
            child: TextButton.icon(
              onPressed: onCancel,
              style: TextButton.styleFrom(
                foregroundColor: AppTheme.textSecondary,
              ),
              icon: const Icon(Icons.close, size: 16),
              label: const Text('إلغاء المعالجة'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepRow({
    required int index,
    required String title,
    required bool isDone,
    required bool isCurrent,
  }) {
    Color iconColor;
    Widget iconWidget;

    if (isDone) {
      iconColor = AppTheme.success;
      iconWidget = const Icon(Icons.check_circle, size: 18, color: AppTheme.success);
    } else if (isCurrent) {
      iconColor = AppTheme.primaryDark;
      iconWidget = const SizedBox(
        width: 14,
        height: 14,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryDark),
        ),
      );
    } else {
      iconColor = AppTheme.textSecondary.withValues(alpha: 0.4);
      iconWidget = Container(
        width: 10,
        height: 10,
        decoration: BoxDecoration(
          color: iconColor,
          shape: BoxShape.circle,
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: isCurrent ? AppTheme.primaryBg.withValues(alpha: 0.3) : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Container(
            width: 20,
            alignment: Alignment.center,
            child: iconWidget,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 12,
                fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
                color: isDone || isCurrent ? AppTheme.textPrimary : AppTheme.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
