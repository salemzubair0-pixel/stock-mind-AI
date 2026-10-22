import 'package:flutter/material.dart';
import '../../../core/models/import_file_model.dart';
import '../../../core/models/upload_state.dart';
import '../../../core/services/device_file_scanner.dart';
import '../../../core/theme/app_theme.dart';
import '../widgets/android_detected_files_panel.dart';
import '../widgets/backend_connection_status.dart';
import '../widgets/file_dropzone_card.dart';
import '../widgets/file_preview_card.dart';
import '../widgets/mobile_app_bar.dart';
import '../widgets/quick_import_options.dart';
import '../widgets/upload_error_card.dart';
import '../widgets/upload_progress_card.dart';
import '../widgets/upload_success_card.dart';

class FileImportMobileView extends StatelessWidget {
  final ImportUploadState uploadState;
  final ImportFileModel currentFile;
  final VoidCallback onPickFile;
  final VoidCallback onStartUpload;
  final VoidCallback onCancelUpload;
  final VoidCallback onProceedToProcessing;
  final VoidCallback onResetToIdle;
  final ValueChanged<ImportUploadState> onSimulateStateChange;
  final Future<void> Function(List<int> bytes, String fileName) onFileDropped;
  final bool backendOnline;
  final bool backendChecked;
  final bool checkingBackend;
  final String backendStatusText;
  final VoidCallback onRefreshBackendStatus;
  final bool showDeviceFiles;
  final List<DiscoveredFileItem> discoveredFiles;
  final bool scanningDeviceFiles;
  final VoidCallback onRefreshDeviceFiles;
  final ValueChanged<DiscoveredFileItem> onSelectDiscoveredFile;

  const FileImportMobileView({
    super.key,
    required this.uploadState,
    required this.currentFile,
    required this.onPickFile,
    required this.onStartUpload,
    required this.onCancelUpload,
    required this.onProceedToProcessing,
    required this.onResetToIdle,
    required this.onSimulateStateChange,
    required this.onFileDropped,
    required this.backendOnline,
    required this.backendChecked,
    required this.checkingBackend,
    required this.backendStatusText,
    required this.onRefreshBackendStatus,
    required this.showDeviceFiles,
    required this.discoveredFiles,
    required this.scanningDeviceFiles,
    required this.onRefreshDeviceFiles,
    required this.onSelectDiscoveredFile,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: MobileAppBar(
        onHelpTap: () => _showHelpBottomSheet(context),
        onProfileTap: () {},
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              BackendConnectionStatus(
                isOnline: backendOnline,
                isChecked: backendChecked,
                isChecking: checkingBackend,
                message: backendStatusText,
                onRefresh: onRefreshBackendStatus,
              ),
              const SizedBox(height: 18),
              // Top Title & Subtitle (shown in Idle and File Selected states)
              if (uploadState == ImportUploadState.idle ||
                  uploadState == ImportUploadState.fileSelected) ...[
                const Text(
                  'ارفع بياناتك وابدأ رحلة التحليل الذكي',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimary,
                    height: 1.3,
                  ),
                  textAlign: TextAlign.start,
                ),
                const SizedBox(height: 8),
                Text(
                  'ارفع ملف Excel أو CSV يحتوي على بياناتك، وسيقوم StockMind AI بمعالجة الملف واكتشاف الأنماط تلقائياً في الخطوة التالية.',
                  style: TextStyle(
                    fontSize: 13,
                    color: AppTheme.textSecondary.withValues(alpha: 0.95),
                    height: 1.5,
                  ),
                  textAlign: TextAlign.start,
                ),
                const SizedBox(height: 22),
              ],

              // Dynamic State Card View
              _buildStateContent(),

              const SizedBox(height: 24),

              // Quick Import Options (Idle State only)
              if (uploadState == ImportUploadState.idle) ...[
                QuickImportOptionsMobile(
                  onLocalPick: onPickFile,
                ),
                if (showDeviceFiles) ...[
                  const SizedBox(height: 16),
                  AndroidDetectedFilesPanel(
                    files: discoveredFiles,
                    isScanning: scanningDeviceFiles,
                    onRefresh: onRefreshDeviceFiles,
                    onSelectFile: onSelectDiscoveredFile,
                  ),
                ],
              ],

              // const SizedBox(height: 32),

              // Demo State Switcher (To easily test and demonstrate all 5 screenshot states)
              // _buildDemoStateBar(),
              // const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStateContent() {
    switch (uploadState) {
      case ImportUploadState.idle:
        return FileDropzoneCard(
          onPickFile: onPickFile,
          onFileDropped: onFileDropped,
        );

      case ImportUploadState.fileSelected:
        return FilePreviewCard(
          file: currentFile,
          onChangeFile: onPickFile,
          onDeleteFile: onResetToIdle,
          onStartUpload: onStartUpload,
        );

      case ImportUploadState.uploading:
        return UploadProgressCard(file: currentFile, onCancel: onCancelUpload);

      case ImportUploadState.success:
        return UploadSuccessCard(
          file: currentFile,
          onProceedToProcessing: onProceedToProcessing,
          onReplaceDocument: onResetToIdle,
        );

      case ImportUploadState.error:
        return UploadErrorCard(
          file: currentFile,
          onRetry: onStartUpload,
          onPickAnotherFile: onPickFile,
        );
    }
  }

  // Widget _buildDemoStateBar() {
  //   return Container(
  //     padding: const EdgeInsets.all(12),
  //     decoration: BoxDecoration(
  //       color: AppTheme.surface,
  //       borderRadius: BorderRadius.circular(14),
  //       border: Border.all(color: AppTheme.border),
  //     ),
  //     child: Column(
  //       crossAxisAlignment: CrossAxisAlignment.start,
  //       children: [
  //         Row(
  //           children: [
  //             const Icon(Icons.tune, size: 16, color: AppTheme.primaryDark),
  //             const SizedBox(width: 6),
  //             Text(
  //               'استعراض الحالات الخمس (Demo Selector):',
  //               style: TextStyle(
  //                 fontSize: 11,
  //                 fontWeight: FontWeight.bold,
  //                 color: AppTheme.textSecondary.withValues(alpha: 0.9),
  //               ),
  //             ),
  //           ],
  //         ),
  //         const SizedBox(height: 8),
  //         SingleChildScrollView(
  //           scrollDirection: Axis.horizontal,
  //           child: Row(
  //             children: [
  //               _buildDemoButton('1. البداية', ImportUploadState.idle),
  //               const SizedBox(width: 6),
  //               _buildDemoButton('2. تحديد الملف', ImportUploadState.fileSelected),
  //               const SizedBox(width: 6),
  //               _buildDemoButton('3. الرفع', ImportUploadState.uploading),
  //               const SizedBox(width: 6),
  //               _buildDemoButton('4. النجاح', ImportUploadState.success),
  //               const SizedBox(width: 6),
  //               _buildDemoButton('5. الخطأ', ImportUploadState.error),
  //             ],
  //           ),
  //         ),
  //       ],
  //     ),
  //   );
  // }

  // Widget _buildDemoButton(String label, ImportUploadState targetState) {
  //   final isSelected = uploadState == targetState;
  //   return GestureDetector(
  //     onTap: () => onSimulateStateChange(targetState),
  //     child: Container(
  //       padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
  //       decoration: BoxDecoration(
  //         color: isSelected ? AppTheme.primaryDark : AppTheme.background,
  //         borderRadius: BorderRadius.circular(8),
  //         border: Border.all(
  //           color: isSelected ? AppTheme.primaryDark : AppTheme.border,
  //         ),
  //       ),
  //       child: Text(
  //         label,
  //         style: TextStyle(
  //           fontSize: 11,
  //           fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
  //           color: isSelected ? Colors.white : AppTheme.textSecondary,
  //         ),
  //       ),
  //     ),
  //   );
  // }

  void _showHelpBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'دليل استيراد الملفات في StockMind AI',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            const Text(
              '• يدعم النظام ملفات Excel (.xlsx, .xls) و CSV.\n'
              '• الحد الأقصى للملف الواحد هو 50 ميجابايت.\n'
              '• يقوم الذكاء الاصطناعي بالتعرف التلقائي على أسماء الأعمدة دون التقيد بترتيب معين.',
              style: TextStyle(fontSize: 13, height: 1.6),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('فهمت ذلك'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
