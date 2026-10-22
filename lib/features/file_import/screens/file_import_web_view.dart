import 'package:flutter/material.dart';
import '../../../core/models/import_file_model.dart';
import '../../../core/models/upload_state.dart';
import '../../../core/services/device_file_scanner.dart';
import '../../../core/theme/app_theme.dart';
import '../widgets/android_detected_files_panel.dart';
import '../widgets/backend_connection_status.dart';
import '../widgets/diagnostics_sidebar.dart';
import '../widgets/discovered_schema_preview.dart';
import '../widgets/file_dropzone_card.dart';
import '../widgets/file_preview_card.dart';
import '../widgets/quick_import_options.dart';
import '../widgets/upload_error_card.dart';
import '../widgets/upload_progress_card.dart';
import '../widgets/upload_success_card.dart';
import '../widgets/web_compliance_footer.dart';
import '../widgets/web_header_bar.dart';

class FileImportWebView extends StatelessWidget {
  final ImportUploadState uploadState;
  final ImportFileModel currentFile;
  final VoidCallback onPickFile;
  final Future<void> Function(List<int> bytes, String fileName) onFileDropped;
  final VoidCallback onStartUpload;
  final VoidCallback onCancelUpload;
  final VoidCallback onProceedToProcessing;
  final VoidCallback onResetToIdle;
  final ValueChanged<ImportUploadState> onSimulateStateChange;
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

  const FileImportWebView({
    super.key,
    required this.uploadState,
    required this.currentFile,
    required this.onPickFile,
    required this.onFileDropped,
    required this.onStartUpload,
    required this.onCancelUpload,
    required this.onProceedToProcessing,
    required this.onResetToIdle,
    required this.onSimulateStateChange,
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
      body: Column(
        children: [
          // Desktop Top Header
          WebHeaderBar(
            activeStep: uploadState == ImportUploadState.success ? 1 : 0,
            onStepChanged: (step) {
              if (step == 1) onProceedToProcessing();
            },
          ),

          // Main Scrollable Area
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  const SizedBox(height: 24),
                  Center(
                    child: Container(
                      constraints: const BoxConstraints(maxWidth: 1040),
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: BackendConnectionStatus(
                        isOnline: backendOnline,
                        isChecked: backendChecked,
                        isChecking: checkingBackend,
                        message: backendStatusText,
                        onRefresh: onRefreshBackendStatus,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Horizontal Stepper Bar (Matching Web screenshot)
                  _buildWebStepper(),
                  const SizedBox(height: 24),

                  // Page Main Title
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      children: [
                        // Subtitle Pill
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF0FDF4),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: AppTheme.accent.withValues(alpha: 0.3),
                            ),
                          ),
                          child: Row(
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
                              const SizedBox(width: 8),
                              const Text(
                                'بوابة استيراد البيانات المالية والتشغيلية',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: AppTheme.primaryDark,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),

                        const Text(
                          'ارفع بياناتك وابدأ رحلة التحليل الذكي',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'ارفع ملف Excel أو CSV يحتوي على بياناتك، وسيقوم StockMind AI بمعالجة الملف واكتشاف الأنماط تلقائياً في الخطوة التالية.',
                          style: TextStyle(
                            fontSize: 14,
                            color: AppTheme.textSecondary.withValues(
                              alpha: 0.9,
                            ),
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Central Working Area (Responsive Container)
                  Center(
                    child: Container(
                      constraints: const BoxConstraints(maxWidth: 1040),
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: _buildMainContent(context),
                    ),
                  ),

                  const SizedBox(height: 48),

                  // Demo State Switcher (Useful for instant toggling during review)
                  // _buildDemoBar(),
                  // const SizedBox(height: 32),

                  // Compliance Footer
                  const WebComplianceFooter(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWebStepper() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _buildStepNode(
            stepNumber: '1',
            title: 'تحديد الملف',
            isCompleted: uploadState != ImportUploadState.idle,
            isActive: uploadState == ImportUploadState.idle,
          ),
          _buildStepDivider(isCompleted: uploadState != ImportUploadState.idle),
          _buildStepNode(
            stepNumber: '2',
            title: 'رفع الحزمة',
            isCompleted: uploadState == ImportUploadState.success,
            isActive:
                uploadState == ImportUploadState.fileSelected ||
                uploadState == ImportUploadState.uploading,
          ),
          _buildStepDivider(
            isCompleted: uploadState == ImportUploadState.success,
          ),
          _buildStepNode(
            stepNumber: '3',
            title: 'المعالجة الذكية',
            isCompleted: false,
            isActive: uploadState == ImportUploadState.success,
          ),
          _buildStepDivider(isCompleted: false),
          _buildStepNode(
            stepNumber: '4',
            title: 'التحليل النهائي',
            isCompleted: false,
            isActive: false,
          ),
        ],
      ),
    );
  }

  Widget _buildStepNode({
    required String stepNumber,
    required String title,
    required bool isCompleted,
    required bool isActive,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: isCompleted
                ? AppTheme.primaryDark
                : (isActive ? AppTheme.primaryDark : AppTheme.background),
            shape: BoxShape.circle,
            border: Border.all(
              color: (isCompleted || isActive)
                  ? AppTheme.primaryDark
                  : AppTheme.border,
            ),
          ),
          child: Center(
            child: isCompleted
                ? const Icon(Icons.check, size: 16, color: Colors.white)
                : Text(
                    stepNumber,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: isActive ? Colors.white : AppTheme.textSecondary,
                    ),
                  ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          title,
          style: TextStyle(
            fontSize: 12,
            fontWeight: (isCompleted || isActive)
                ? FontWeight.bold
                : FontWeight.w500,
            color: (isCompleted || isActive)
                ? AppTheme.textPrimary
                : AppTheme.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildStepDivider({required bool isCompleted}) {
    return Container(
      width: 48,
      height: 2,
      margin: const EdgeInsets.symmetric(horizontal: 10),
      color: isCompleted ? AppTheme.primaryDark : AppTheme.border,
    );
  }

  Widget _buildMainContent(BuildContext context) {
    switch (uploadState) {
      case ImportUploadState.idle:
        return Column(
          children: [
            Container(
              constraints: const BoxConstraints(maxWidth: 620),
              child: FileDropzoneCard(
                onPickFile: onPickFile,
                onFileDropped: onFileDropped,
              ),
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
            const SizedBox(height: 36),
            const WebFeatureHighlightCards(),
          ],
        );

      case ImportUploadState.fileSelected:
        return Column(
          children: [
            Container(
              constraints: const BoxConstraints(maxWidth: 660),
              child: FilePreviewCard(
                file: currentFile,
                onChangeFile: onPickFile,
                onDeleteFile: onResetToIdle,
                onStartUpload: onStartUpload,
              ),
            ),
            const SizedBox(height: 28),
            DiscoveredSchemaPreview(file: currentFile),
          ],
        );

      case ImportUploadState.uploading:
        return Container(
          constraints: const BoxConstraints(maxWidth: 660),
          child: UploadProgressCard(
            file: currentFile,
            onCancel: onCancelUpload,
          ),
        );

      case ImportUploadState.success:
        return Column(
          children: [
            Container(
              constraints: const BoxConstraints(maxWidth: 680),
              child: UploadSuccessCard(
                file: currentFile,
                onProceedToProcessing: onProceedToProcessing,
                onReplaceDocument: onResetToIdle,
              ),
            ),
            const SizedBox(height: 28),
            _buildWebSuccessCards(),
          ],
        );

      case ImportUploadState.error:
        // Two-column error layout matching web screenshot 2
        return Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Left (in LTR) or Right in RTL: Sidebar
            const SizedBox(width: 310, child: DiagnosticsSidebar()),
            const SizedBox(width: 24),
            // Main Error Box
            Expanded(
              child: UploadErrorCard(
                file: currentFile,
                onRetry: onStartUpload,
                onPickAnotherFile: onPickFile,
              ),
            ),
          ],
        );
    }
  }

  Widget _buildWebSuccessCards() {
    return Row(
      children: [
        // 1. Completion rate
        Expanded(
          child: _buildSuccessDetailCard(
            title: 'اكتمال الحقول',
            value: '99.8%',
            subtitle: 'تطابق الحقول الحسابية لبيانات الإيراد وتاريخ الصفقة',
            icon: Icons.table_view_outlined,
          ),
        ),
        const SizedBox(width: 16),
        // // 2. Cognitive Model
        // Expanded(
        //   child: _buildSuccessDetailCard(
        //     title: 'نموذج الاستيعاب المعرفي',
        //     value: 'FinBERTa-v4',
        //     subtitle: 'مهيأ ومربوط مسبقاً لتصنيف قطاعات التداول تلقائياً',
        //     icon: Icons.psychology_outlined,
        //   ),
        // ),
        const SizedBox(width: 16),
        // 3. Cloud Isolation
        Expanded(
          child: _buildSuccessDetailCard(
            title: 'التوثيق والأمان',
            value: 'معزول سحابياً',
            subtitle: 'محمي بموجب سياسات عدم الاحتفاظ خارج جلسة التحليل',
            icon: Icons.shield_outlined,
          ),
        ),
      ],
    );
  }

  Widget _buildSuccessDetailCard({
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 11,
                  color: AppTheme.textSecondary,
                ),
              ),
              Icon(icon, size: 18, color: AppTheme.primaryDark),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            style: const TextStyle(
              fontSize: 11,
              color: AppTheme.textSecondary,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  // Widget _buildDemoBar() {
  //   return Container(
  //     constraints: const BoxConstraints(maxWidth: 680),
  //     padding: const EdgeInsets.all(14),
  //     decoration: BoxDecoration(
  //       color: AppTheme.surface,
  //       borderRadius: BorderRadius.circular(16),
  //       border: Border.all(color: AppTheme.border),
  //     ),
  //     child: SingleChildScrollView(
  //       scrollDirection: Axis.horizontal,
  //       child: Row(
  //         mainAxisAlignment: MainAxisAlignment.center,
  //         children: [
  //           const Icon(Icons.tune, size: 18, color: AppTheme.primaryDark),
  //           const SizedBox(width: 8),
  //           const Text(
  //             'محاكي حالات الاستيراد (Demo):',
  //             style: TextStyle(
  //               fontSize: 12,
  //               fontWeight: FontWeight.bold,
  //               color: AppTheme.textPrimary,
  //             ),
  //           ),
  //           const SizedBox(width: 14),
  //           _buildDemoButton('1. البداية', ImportUploadState.idle),
  //           const SizedBox(width: 8),
  //           _buildDemoButton('2. تحديد الملف', ImportUploadState.fileSelected),
  //           const SizedBox(width: 8),
  //           _buildDemoButton('3. الرفع', ImportUploadState.uploading),
  //           const SizedBox(width: 8),
  //           _buildDemoButton('4. النجاح', ImportUploadState.success),
  //           const SizedBox(width: 8),
  //           _buildDemoButton('5. الخطأ', ImportUploadState.error),
  //         ],
  //       ),
  //     ),
  //   );
  // }

  // Widget _buildDemoButton(String label, ImportUploadState target) {
  //   final isSelected = uploadState == target;
  //   return GestureDetector(
  //     onTap: () => onSimulateStateChange(target),
  //     child: Container(
  //       padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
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
  //           fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
  //           color: isSelected ? Colors.white : AppTheme.textSecondary,
  //         ),
  //       ),
  //     ),
  //   );
  // }
}
