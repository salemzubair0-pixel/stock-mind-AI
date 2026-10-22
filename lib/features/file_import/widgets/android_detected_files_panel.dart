import 'package:flutter/material.dart';

import '../../../core/services/device_file_scanner.dart';
import '../../../core/theme/app_theme.dart';

class AndroidDetectedFilesPanel extends StatelessWidget {
  final List<DiscoveredFileItem> files;
  final bool isScanning;
  final VoidCallback onRefresh;
  final ValueChanged<DiscoveredFileItem> onSelectFile;

  const AndroidDetectedFilesPanel({
    super.key,
    required this.files,
    required this.isScanning,
    required this.onRefresh,
    required this.onSelectFile,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(
                Icons.phone_android_rounded,
                color: AppTheme.primaryDark,
                size: 21,
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'ملفات وصلت إلى المحاكي أو ذاكرة الجهاز',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimary,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'إعادة البحث عن الملفات',
                onPressed: isScanning ? null : onRefresh,
                icon: isScanning
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.refresh_rounded),
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
          if (isScanning && files.isEmpty) ...[
            const SizedBox(height: 8),
            const LinearProgressIndicator(minHeight: 2),
          ] else if (files.isEmpty) ...[
            const SizedBox(height: 4),
            const Text(
              'لم تُكتشف ملفات قابلة للقراءة تلقائيًا. قد يمنع Android الوصول المباشر لبعض المجلدات؛ استخدم زر «اختيار الملف» لفتح مدير الملفات واختيار الملف من Downloads أو Documents.',
              style: TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 12,
                height: 1.45,
              ),
            ),
          ] else ...[
            const SizedBox(height: 4),
            ...files.take(6).map(
              (file) => ListTile(
                contentPadding: EdgeInsets.zero,
                dense: true,
                leading: const Icon(
                  Icons.description_outlined,
                  color: AppTheme.primaryDark,
                ),
                title: Text(
                  file.cleanFileName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                subtitle: Text(
                  '${file.sizeFormatted} • ${file.extension.toUpperCase()}',
                  style: const TextStyle(fontSize: 11),
                ),
                trailing: const Icon(Icons.chevron_left_rounded),
                onTap: () => onSelectFile(file),
              ),
            ),
            if (files.length > 6)
              Text(
                'تم العثور على ${files.length} ملفات؛ يعرض هنا أول 6 فقط.',
                style: const TextStyle(
                  fontSize: 11,
                  color: AppTheme.textSecondary,
                ),
              ),
          ],
        ],
      ),
    );
  }
}
