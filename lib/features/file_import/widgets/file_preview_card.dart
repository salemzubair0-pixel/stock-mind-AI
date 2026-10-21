import 'package:flutter/material.dart';
import '../../../core/models/import_file_model.dart';
import '../../../core/theme/app_theme.dart';

class FilePreviewCard extends StatelessWidget {
  final ImportFileModel file;
  final VoidCallback onChangeFile;
  final VoidCallback onDeleteFile;
  final VoidCallback onStartUpload;

  const FilePreviewCard({
    super.key,
    required this.file,
    required this.onChangeFile,
    required this.onDeleteFile,
    required this.onStartUpload,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Top status badge
        Align(
          alignment: Alignment.centerRight,
          child: Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppTheme.successBg,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppTheme.accent.withValues(alpha: 0.3)),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.verified_outlined,
                  size: 16,
                  color: AppTheme.success,
                ),
                SizedBox(width: 6),
                Text(
                  'جاهز للتحليل',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.success,
                  ),
                ),
              ],
            ),
          ),
        ),

        // Headline & Subtitle matching Image 2
        const Text(
          'ارفع بياناتك وابدأ رحلة التحليل الذكي',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: AppTheme.textPrimary,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        const Text(
          'ارفع ملف Excel أو CSV يحتوي على بياناتك، وسيقوم StockMind AI\nبمعالجة الملف واكتشاف الأنماط تلقائياً في الخطوة التالية.',
          style: TextStyle(
            fontSize: 13,
            color: AppTheme.textSecondary,
            height: 1.5,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 18),

        // Main File Card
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
              // File header row
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // File Excel icon with XLSX tag
                  Stack(
                    alignment: Alignment.bottomCenter,
                    children: [
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF0FDF4),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: AppTheme.accent.withValues(alpha: 0.3),
                          ),
                        ),
                        child: const Icon(
                          Icons.table_chart_outlined,
                          size: 30,
                          color: AppTheme.primaryDark,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.primaryDark,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Text(
                          'XLSX',
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 14),

                  // File name and size
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          file.name,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${file.size} • ${file.fileType}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Delete / Trash Icon
                  IconButton(
                    onPressed: onDeleteFile,
                    icon: const Icon(
                      Icons.delete_outline,
                      color: AppTheme.error,
                      size: 22,
                    ),
                    tooltip: 'حذف الملف',
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // Rows and Columns metrics box
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  color: AppTheme.background,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppTheme.border),
                ),
                child: Row(
                  children: [
                    // Rows
                    Expanded(
                      child: Row(
                        children: [
                          const Icon(
                            Icons.format_list_bulleted,
                            size: 18,
                            color: AppTheme.textSecondary,
                          ),
                          const SizedBox(width: 8),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'الأسطر المكتشفة',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: AppTheme.textSecondary,
                                ),
                              ),
                              Text(
                                '${file.rowCount.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},')} سجل',
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    Container(width: 1, height: 36, color: AppTheme.border),

                    // Columns
                    Expanded(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.view_column_outlined,
                            size: 18,
                            color: AppTheme.textSecondary,
                          ),
                          const SizedBox(width: 8),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'الأعمدة',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: AppTheme.textSecondary,
                                ),
                              ),
                              Text(
                                '${file.columnCount} عمود',
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.textPrimary,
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
              const SizedBox(height: 14),

              // Change file button
              InkWell(
                onTap: onChangeFile,
                borderRadius: BorderRadius.circular(8),
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.sync, size: 16, color: AppTheme.primary),
                      SizedBox(width: 6),
                      Text(
                        'تغيير الملف',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Waiting Callout info box
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFEFF6FF).withValues(alpha: 0.7),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFBFDBFE)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.info_outline,
                color: Color(0xFF1D4ED8),
                size: 20,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'جاهز للرفع والمعالجة',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1E3A8A),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'الملف قيد الانتظار المحلي — اضغط على "رفع الملف" أدناه لبدء عملية الفحص واستخلاص الأنماط عبر الذكاء الاصطناعي.',
                      style: TextStyle(
                        fontSize: 12,
                        color: const Color(0xFF1E40AF).withValues(alpha: 0.9),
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

        // Pre-checks list card
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppTheme.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppTheme.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'الفحوصات التلقائية المسبقة',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 12),
              _buildCheckItem(
                title: 'صيغة الملف وترميز النصوص (UTF-8)',
                status: file.encodingStatus,
                statusColor: file.isEncodingValid
                    ? AppTheme.success
                    : AppTheme.error,
              ),
              const Divider(height: 18),
              _buildCheckItem(
                title: 'تطابق الحقول الزمنية والمالية',
                status: file.fieldsMatchStatus,
                statusColor: file.isFieldsMatchValid
                    ? AppTheme.success
                    : AppTheme.warning,
              ),
              const Divider(height: 18),
              _buildCheckItem(
                title: 'الخلو من البيانات المعطوبة',
                status: '${file.dataPurityPercentage.toStringAsFixed(1)}%',
                statusColor: file.dataPurityPercentage >= 95.0
                    ? AppTheme.success
                    : AppTheme.warning,
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // Main Upload Button
        SizedBox(
          height: 50,
          child: ElevatedButton.icon(
            onPressed: onStartUpload,
            icon: const Icon(Icons.cloud_upload_outlined, size: 22),
            label: const Text(
              'رفع الملف',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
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

        // Security encryption note
        const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.lock_outline, size: 14, color: AppTheme.textSecondary),
            SizedBox(width: 6),
            Text(
              'نقل محمي ومشفر بالكامل بتشفير AES-256 القياسي',
              style: TextStyle(fontSize: 11, color: AppTheme.textSecondary),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildCheckItem({
    required String title,
    required String status,
    required Color statusColor,
  }) {
    return Row(
      children: [
        Icon(Icons.check_circle_outline, size: 18, color: statusColor),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(fontSize: 12, color: AppTheme.textPrimary),
          ),
        ),
        Text(
          status,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: statusColor,
          ),
        ),
      ],
    );
  }
}
