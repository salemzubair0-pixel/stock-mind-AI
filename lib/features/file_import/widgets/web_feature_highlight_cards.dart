import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class WebFeatureHighlightCards extends StatelessWidget {
  const WebFeatureHighlightCards({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _buildWebFeatureCard(
            title: 'استكشاف تلقائي للأعمدة',
            desc:
                'تعرف ذاتي دقيق على أسماء الحقول والمؤشرات المحاسبية دون الحاجة إلى ترتيب مسبق أو جهد يدوي.',
            icon: Icons.auto_awesome_outlined,
          ),
        ),
        const SizedBox(width: 20),
        Expanded(
          child: _buildWebFeatureCard(
            title: 'معالجة سريعة وفورية',
            desc:
                'جاهزية فورية لنقل الأصول والبيانات تمهيداً لتحليل الذكاء الاصطناعي الاستباقي في المرحلة اللاحقة.',
            icon: Icons.bolt_outlined,
          ),
        ),
      ],
    );
  }

  Widget _buildWebFeatureCard({
    required String title,
    required String desc,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: AppTheme.background,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppTheme.border),
            ),
            child: Icon(icon, color: AppTheme.primaryDark, size: 20),
          ),
          const SizedBox(height: 14),
          Text(
            title,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            desc,
            style: TextStyle(
              fontSize: 12,
              color: AppTheme.textSecondary.withValues(alpha: 0.9),
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
