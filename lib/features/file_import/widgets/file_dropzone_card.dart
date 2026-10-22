import 'package:desktop_drop/desktop_drop.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';

class FileDropzoneCard extends StatefulWidget {
  final VoidCallback onPickFile;
  final Future<void> Function(List<int> bytes, String fileName)? onFileDropped;

  const FileDropzoneCard({
    super.key,
    required this.onPickFile,
    this.onFileDropped,
  });

  @override
  State<FileDropzoneCard> createState() => _FileDropzoneCardState();
}

class _FileDropzoneCardState extends State<FileDropzoneCard> {
  bool _isDragging = false;

  bool get _supportsExternalDrop =>
      kIsWeb ||
      defaultTargetPlatform == TargetPlatform.windows ||
      defaultTargetPlatform == TargetPlatform.macOS ||
      defaultTargetPlatform == TargetPlatform.linux;

  @override
  Widget build(BuildContext context) {
    final card = _buildCard();
    if (!_supportsExternalDrop || widget.onFileDropped == null) return card;

    return DropTarget(
      onDragEntered: (_) {
        if (mounted) setState(() => _isDragging = true);
      },
      onDragExited: (_) {
        if (mounted) setState(() => _isDragging = false);
      },
      onDragDone: (details) async {
        if (mounted) setState(() => _isDragging = false);
        if (details.files.isEmpty) return;

        try {
          final droppedFile = details.files.first;
          final bytes = await droppedFile.readAsBytes();
          if (!mounted) return;
          if (bytes.isEmpty) {
            _showMessage('الملف المسحوب فارغ أو تعذرت قراءته.');
            return;
          }
          await widget.onFileDropped!(bytes, droppedFile.name);
        } catch (error) {
          if (mounted) _showMessage('تعذرت قراءة الملف المسحوب: $error');
        }
      },
      child: card,
    );
  }

  Widget _buildCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      decoration: BoxDecoration(
        color: _isDragging ? const Color(0xFFECFDF5) : AppTheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: _isDragging ? AppTheme.accent : AppTheme.border,
          width: _isDragging ? 2 : 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            alignment: Alignment.bottomRight,
            children: [
              Container(
                width: 76,
                height: 76,
                decoration: const BoxDecoration(
                  color: Color(0xFFF0FDF4),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.cloud_upload_outlined,
                  size: 40,
                  color: AppTheme.primaryDark,
                ),
              ),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: const BoxDecoration(
                  color: AppTheme.accent,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.add, size: 14, color: Colors.white),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            _isDragging ? 'أفلت الملف الآن' : 'اسحب الملف وأفلته هنا',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            _supportsExternalDrop
                ? 'أو اختر ملفاً من جهازك مباشرة'
                : 'اختر الملف من جهازك أو من مدير الملفات',
            style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 320),
            child: SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                onPressed: widget.onPickFile,
                icon: const Icon(Icons.add_circle_outline, size: 20),
                label: const Text(
                  'اختيار الملف',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryDark,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          Container(
            width: double.infinity,
            constraints: const BoxConstraints(maxWidth: 460),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: AppTheme.background,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.border),
            ),
            child: Column(
              children: [
                const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.description_outlined,
                      size: 18,
                      color: AppTheme.primaryDark,
                    ),
                    SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        'الصيغ المدعومة: Excel (.xlsx, .xls) و CSV (.csv)',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textPrimary,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.verified_outlined,
                      size: 16,
                      color: AppTheme.accent,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        'لا يشترط قالب محدد للملف — يتم فحص الأعمدة قبل الرفع',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppTheme.textSecondary.withValues(alpha: 0.9),
                        ),
                        textAlign: TextAlign.center,
                      ),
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

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}
