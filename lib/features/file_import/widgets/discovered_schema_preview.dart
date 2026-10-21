import 'package:flutter/material.dart';
import '../../../core/models/import_file_model.dart';
import '../../../core/theme/app_theme.dart';

class DiscoveredSchemaPreview extends StatelessWidget {
  final ImportFileModel file;

  const DiscoveredSchemaPreview({super.key, required this.file});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Schema Card
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: AppTheme.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppTheme.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Row(
                    children: [
                      Icon(
                        Icons.schema_outlined,
                        size: 20,
                        color: AppTheme.primaryDark,
                      ),
                      SizedBox(width: 8),
                      Text(
                        'المخطط المكتشف مبدئياً للأعمدة',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                    ],
                  ),

                  // Container(
                  //   padding: const EdgeInsets.symmetric(
                  //     horizontal: 10,
                  //     vertical: 4,
                  //   ),
                  //   decoration: BoxDecoration(
                  //     color: const Color(0xFFF0FDF4),
                  //     borderRadius: BorderRadius.circular(20),
                  //     border: Border.all(
                  //       color: AppTheme.accent.withValues(alpha: 0.3),
                  //     ),
                  //   ),
                  //   child: const Row(
                  //     mainAxisSize: MainAxisSize.min,
                  //     children: [
                  //       Icon(
                  //         Icons.shield_outlined,
                  //         size: 14,
                  //         color: AppTheme.primaryDark,
                  //       ),
                  //       SizedBox(width: 6),
                  //       // Text(
                  //       //   'تشفير أثناء النقل TLS 1.3',
                  //       //   style: TextStyle(
                  //       //     fontSize: 11,
                  //       //     fontWeight: FontWeight.bold,
                  //       //     color: AppTheme.primaryDark,
                  //       //   ),
                  //       // ),
                  //     ],
                  //   ),
                  // ),
                ],
              ),
              const SizedBox(height: 16),

              // Discovered Column Pills
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ...file.columns.map(
                    (col) => _buildColumnPill(col.name, col.icon),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryBg.withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: AppTheme.primary.withValues(alpha: 0.2),
                      ),
                    ),
                    child: Text(
                      '+${file.additionalColumnsCount} أعمدة إضافية',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primaryDark,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Divider(height: 1),
              const SizedBox(height: 12),

              // Encoding & Local Isolation status
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'ترميز الملف: ${file.encoding}',
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  const Row(
                    children: [
                      Icon(
                        Icons.cloud_off_outlined,
                        size: 14,
                        color: AppTheme.textSecondary,
                      ),
                      SizedBox(width: 6),
                      Text(
                        'لم يتم إرسال أي بايت للخوادم الخارجية بعد (تخزين محلي مؤقت)',
                        style: TextStyle(
                          fontSize: 11,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // 3 Web compliance cards
        Row(
          children: [
            Expanded(
              child: _buildMiniWebCard(
                title: 'مستودع بيانات مالي',
                subtitle: 'فصل تام للمستأجرين',
                icon: Icons.storage_outlined,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildMiniWebCard(
                title: 'امتثال السياسات',
                subtitle: 'متوافق مع حوكمة البيانات',
                icon: Icons.verified_user_outlined,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildMiniWebCard(
                title: 'معالجة فائقة السرعة',
                subtitle: 'أقل وقت ممكن',
                icon: Icons.speed_outlined,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildColumnPill(String name, String icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppTheme.background,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppTheme.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            name,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(width: 6),
          Text(icon, style: const TextStyle(fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildMiniWebCard({
    required String title,
    required String subtitle,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.border),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppTheme.background,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: AppTheme.primaryDark, size: 20),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimary,
                  ),
                ),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 10,
                    color: AppTheme.textSecondary,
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
