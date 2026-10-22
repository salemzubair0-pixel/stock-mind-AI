import 'package:flutter/material.dart';
import '../../../core/models/import_file_model.dart';
import '../../../core/theme/app_theme.dart';

class UploadErrorCard extends StatelessWidget {
  final ImportFileModel file;
  final VoidCallback onRetry;
  final VoidCallback onPickAnotherFile;

  const UploadErrorCard({
    super.key,
    required this.file,
    required this.onRetry,
    required this.onPickAnotherFile,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Error Red Warning Icon
        Container(
          width: 88,
          height: 88,
          decoration: const BoxDecoration(
            color: Color(0xFFFEE2E2),
            shape: BoxShape.circle,
          ),
          child: const Center(
            child: Icon(
              Icons.warning_amber_rounded,
              size: 46,
              color: AppTheme.error,
            ),
          ),
        ),
        const SizedBox(height: 18),

        // Error Title & Description
        const Text(
          'تعذر رفع الملف',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: AppTheme.textPrimary,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          (file.errorCode?.trim().isNotEmpty ?? false)
              ? file.errorCode!.trim()
              : 'تعذر رفع الملف. تحقق من اتصال الإنترنت وحالة الخادم ثم حاول مجددًا.',
          style: const TextStyle(
            fontSize: 13,
            color: AppTheme.textSecondary,
            height: 1.5,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 24),

        // Failed File Info Card
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppTheme.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppTheme.border, width: 1.2),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.03),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: [
              // Header row
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFEE2E2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Text(
                      'فشل الرفع',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.error,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        file.name,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      Text(
                        '${file.size} • ورقة بيانات مالية',
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 12),
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: const Color(0xFFEFF6FF),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.table_chart_outlined,
                      color: Color(0xFF2563EB),
                      size: 24,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Red Error Progress Indicator
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEF2F2),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFFECACA)),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          file.stoppedAtPercentage == null
                              ? 'لم يكتمل الرفع'
                              : 'توقف عند ${file.stoppedAtPercentage!.toInt()}%',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.error,
                          ),
                        ),
                        Row(
                          children: [
                            const Icon(
                              Icons.error_outline,
                              size: 14,
                              color: AppTheme.error,
                            ),
                            const SizedBox(width: 4),
                            // Text(
                            //   'رمز: ${file.errorCode ?? 'ERR_UPLOAD_TIMEOUT'}',
                            //   style: const TextStyle(
                            //     fontSize: 11,
                            //     fontWeight: FontWeight.bold,
                            //     color: AppTheme.error,
                            //   ),
                            // ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: SizedBox(
                        height: 8,
                        child: file.stoppedAtPercentage == null
                            ? const ColoredBox(color: Color(0xFFE2E8F0))
                            : LinearProgressIndicator(
                                value: (file.stoppedAtPercentage! / 100.0)
                                    .clamp(0.0, 1.0),
                                backgroundColor: const Color(0xFFE2E8F0),
                                valueColor: const AlwaysStoppedAnimation<Color>(
                                  AppTheme.error,
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Timeout & Packets row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Row(
                      children: [
                        const Icon(
                          Icons.sync_problem,
                          size: 14,
                          color: AppTheme.textSecondary,
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            file.lostPackets == null
                                ? 'تعذر التحقق من الحزم'
                                : '${file.lostPackets} حزم مفقودة',
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppTheme.textSecondary,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        const Icon(
                          Icons.timer_outlined,
                          size: 14,
                          color: AppTheme.textSecondary,
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            file.timeoutSeconds == null
                                ? 'سبب التوقف غير محدد'
                                : 'انقضاء المهلة بعد ${file.timeoutSeconds} ثانية',
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppTheme.textSecondary,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Quick Troubleshooting Card
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: const Color(0xFFEFF6FF).withValues(alpha: 0.6),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFBFDBFE)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(
                    Icons.lightbulb_outline,
                    size: 20,
                    color: Color(0xFF1D4ED8),
                  ),
                  SizedBox(width: 8),
                  Text(
                    'إرشادات سريعة للحل',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E3A8A),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _buildGuideItem(
                icon: Icons.wifi,
                text:
                    'تحقق من استقرار اتصال الإنترنت أو شبكة الواي فاي وقوة الإشارة.',
              ),
              const SizedBox(height: 8),
              _buildGuideItem(
                icon: Icons.file_present_outlined,
                text:
                    'تأكد من أن حجم الملف لا يتجاوز الحد الأقصى (50 ميجابايت).',
              ),
              const SizedBox(height: 8),
              _buildGuideItem(
                icon: Icons.verified_outlined,
                text: 'تأكد من أن امتداد الملف مدعوم (.XLSX, .CSV,).',
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // Primary: Retry Now Button
        SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh, size: 20),
            label: const Text(
              'إعادة المحاولة الآن',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryDark,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Secondary: Pick Another File
        SizedBox(
          width: double.infinity,
          height: 48,
          child: OutlinedButton.icon(
            onPressed: onPickAnotherFile,
            icon: const Icon(Icons.file_upload_outlined, size: 18),
            label: const Text(
              'اختيار ملف آخر',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: AppTheme.textPrimary,
              ),
            ),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: AppTheme.border),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildGuideItem({required IconData icon, required String text}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: const Color(0xFF2563EB)),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFF1E3A8A),
              height: 1.4,
            ),
          ),
        ),
      ],
    );
  }
}
