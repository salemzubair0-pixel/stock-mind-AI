import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class WebComplianceFooter extends StatelessWidget {
  const WebComplianceFooter({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 20),
      decoration: const BoxDecoration(
        color: AppTheme.surface,
        border: Border(top: BorderSide(color: AppTheme.border, width: 1)),
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        runAlignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 16,
        runSpacing: 12,
        children: [
          // Left: Security badges and links
          Wrap(
            spacing: 12,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                'سياسة الخصوصية',
                style: TextStyle(
                  fontSize: 11,
                  color: AppTheme.textSecondary.withValues(alpha: 0.8),
                ),
              ),
              Text(
                'شروط الاستخدام',
                style: TextStyle(
                  fontSize: 11,
                  color: AppTheme.textSecondary.withValues(alpha: 0.8),
                ),
              ),

              // ISO Badge
              // Container(
              //   padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              //   decoration: BoxDecoration(
              //     color: AppTheme.background,
              //     borderRadius: BorderRadius.circular(6),
              //     border: Border.all(color: AppTheme.border),
              //   ),
              //   child: const Row(
              //     mainAxisSize: MainAxisSize.min,
              //     children: [
              //       Icon(Icons.verified_outlined, size: 14, color: AppTheme.accent),
              //       SizedBox(width: 6),
              //       Text(
              //         'ISO 27001 Certified',
              //         style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
              //       ),
              //     ],
              //   ),
              // ),
              // // AES Badge
              // Container(
              //   padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              //   decoration: BoxDecoration(
              //     color: AppTheme.background,
              //     borderRadius: BorderRadius.circular(6),
              //     border: Border.all(color: AppTheme.border),
              //   ),
              //   child: const Row(
              //     mainAxisSize: MainAxisSize.min,
              //     children: [
              //       Icon(Icons.lock_outline, size: 14, color: AppTheme.primary),
              //       SizedBox(width: 6),
              //       Text(
              //         'تشفير أمن بنكي bit AES-256',
              //         style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
              //       ),
              //     ],
              //   ),
              // ),
            ],
          ),

          // Right: Copyright
          Text(
            'حقوق النشر © 2025 StockMind AI • ذكاء الأعمال والتحليلات المالية التنبؤية',
            style: TextStyle(
              fontSize: 11,
              color: AppTheme.textSecondary.withValues(alpha: 0.9),
            ),
          ),
        ],
      ),
    );
  }
}
