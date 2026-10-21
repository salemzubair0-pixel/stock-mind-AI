import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class QuickImportOptionsMobile extends StatelessWidget {
  final VoidCallback onLocalPick;
  // final VoidCallback onCloudPick;

  const QuickImportOptionsMobile({
    super.key,
    required this.onLocalPick,
    // required this.onCloudPick,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Section header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Flexible(
              child: Text(
                'خيارات الاستيراد السريع',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimary,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration: const BoxDecoration(
                    color: AppTheme.accent,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                const Text(
                  'متصل وآمن',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.primary,
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Two quick source cards
        Row(
          children: [
            Expanded(
              child: _buildSourceCard(
                title: 'الملفات المحلية',
                subtitle: 'ذاكرة الجوال',
                icon: Icons.folder_open_outlined,
                iconBg: const Color(0xFFEFF6FF),
                iconColor: const Color(0xFF2563EB),
                onTap: onLocalPick,
              ),
            ),
            // const SizedBox(width: 12),
            // Expanded(
            //   child: _buildSourceCard(
            //     title: 'Cloud / Drive',
            //     subtitle: 'التخزين السحابي',
            //     icon: Icons.sync,
            //     iconBg: const Color(0xFFECFDF5),
            //     iconColor: AppTheme.accent,
            //     onTap: onCloudPick,
            //   ),
            // ),
          ],
        ),
        const SizedBox(height: 16),

        // AI Instant Processing Notice
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFF0FDF4).withValues(alpha: 0.6),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppTheme.primary.withValues(alpha: 0.2)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 4,
                height: 48,
                decoration: BoxDecoration(
                  color: AppTheme.primaryDark,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(
                          Icons.psychology_outlined,
                          size: 18,
                          color: AppTheme.primaryDark,
                        ),
                        SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            'معالجة فورية فائقة الذكاء',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.textPrimary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'بمجرد رفع الملف، سيتولى StockMind تنظيف التكرارات، تصنيف المؤشرات المالية، وحساب التنبؤات.',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary.withValues(alpha: 0.9),
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Security & Speed row
        Row(
          children: [
            // Expanded(
            //   child: Container(
            //     padding: const EdgeInsets.symmetric(
            //       horizontal: 14,
            //       vertical: 12,
            //     ),
            //     decoration: BoxDecoration(
            //       color: AppTheme.surface,
            //       borderRadius: BorderRadius.circular(14),
            //       border: Border.all(color: AppTheme.border),
            //     ),
            //     child: const Row(
            //       children: [
            //         Icon(Icons.lock_outline, size: 20, color: AppTheme.primary),
            //         SizedBox(width: 10),
            //         Expanded(
            //           child: Column(
            //             crossAxisAlignment: CrossAxisAlignment.start,
            //             children: [
            //               // Text(
            //               //   'تشفير بنكي TLS 1.3',
            //               //   style: TextStyle(
            //               //     fontSize: 12,
            //               //     fontWeight: FontWeight.bold,
            //               //     color: AppTheme.textPrimary,
            //               //   ),
            //               // ),
            //               Text(
            //                 'بياناتك مشفرة بالكامل',
            //                 style: TextStyle(
            //                   fontSize: 10,
            //                   color: AppTheme.textSecondary,
            //                 ),
            //               ),
            //             ],
            //           ),
            //         ),
            //       ],
            //     ),
            //   ),
            // ),
            // const SizedBox(width: 12),
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: AppTheme.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppTheme.border),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.bolt_outlined, size: 22, color: AppTheme.accent),
                    SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'معالجة فورية',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                          Text(
                            'نتائج بدون انتظار طويلز',
                            style: TextStyle(
                              fontSize: 10,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSourceCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.border),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: iconColor, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class WebFeatureHighlightCards extends StatelessWidget {
  const WebFeatureHighlightCards({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // Expanded(
        //   child: _buildWebFeatureCard(
        //     title: 'أمان مصرفي وتشفير تام',
        //     desc:
        //         'حماية البيانات محلياً وخادمياً وفق أرفع معايير التشفير المصرفي AES-256 وضوابط الهيئة الوطنية NDMO.',
        //     icon: Icons.shield_outlined,
        //   ),
        // ),
        // const SizedBox(width: 20),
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
