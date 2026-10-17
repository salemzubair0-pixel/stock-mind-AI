import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class AnalysisErrorCard extends StatelessWidget {
  final String errorMessage;
  final String? errorCode;
  final VoidCallback onRetry;

  const AnalysisErrorCard({
    super.key,
    required this.errorMessage,
    this.errorCode,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isMobile = width < 768;

    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(maxWidth: 720),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppTheme.error.withValues(alpha: 0.3)),
        boxShadow: [
          BoxShadow(
            color: AppTheme.error.withValues(alpha: 0.04),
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
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: AppTheme.errorBg,
              shape: BoxShape.circle,
              border: Border.all(color: AppTheme.error.withValues(alpha: 0.2)),
            ),
            child: const Icon(Icons.error_outline, size: 38, color: AppTheme.error),
          ),
          const SizedBox(height: 18),
          const Text(
            'تعذر إكمال التحليل',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            errorMessage,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 13,
              color: AppTheme.textSecondary,
              height: 1.5,
            ),
          ),
          if (errorCode != null) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppTheme.background,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppTheme.border),
              ),
              child: Text(
                'رمز الخطأ: $errorCode',
                style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary, fontFamily: 'monospace'),
              ),
            ),
          ],
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppTheme.background,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.border),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.lightbulb_outline, size: 16, color: AppTheme.warning),
                    SizedBox(width: 8),
                    Text(
                      'نصائح لحل المشكلة:',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
                    ),
                  ],
                ),
                SizedBox(height: 8),
                Text('• تأكد من أن الملف ليس فارغاً ويحتوي على صفوف بيانات صالحة.', style: TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
                SizedBox(height: 4),
                Text('• تأكد من أن السطر الأول يحتوي على أسماء الأعمدة (رؤوس الجداول).', style: TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
                SizedBox(height: 4),
                Text('• الصيغ المدعومة هي .xlsx و .xls و .csv فقط.', style: TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
              ],
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: isMobile ? double.infinity : 260,
            height: 48,
            child: ElevatedButton.icon(
              onPressed: onRetry,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryDark,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              icon: const Icon(Icons.refresh, size: 18),
              label: const Text(
                'إعادة المحاولة واختيار ملف آخر',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
