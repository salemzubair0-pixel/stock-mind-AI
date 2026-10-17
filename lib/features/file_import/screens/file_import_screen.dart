import 'dart:async';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import '../../../core/models/import_file_model.dart';
import '../../../core/models/upload_state.dart';
import '../../../core/responsive/responsive_layout.dart';
import '../../../core/services/file_analysis_service.dart';
import '../../dashboard/screens/dashboard_screen.dart';
import 'file_import_mobile_view.dart';
import 'file_import_web_view.dart';

class FileImportScreen extends StatefulWidget {
  const FileImportScreen({super.key});

  @override
  State<FileImportScreen> createState() => _FileImportScreenState();
}

class _FileImportScreenState extends State<FileImportScreen> {
  ImportUploadState _uploadState = ImportUploadState.idle;
  ImportFileModel _currentFile = ImportFileModel.defaultMock();
  Timer? _uploadTimer;

  @override
  void dispose() {
    _uploadTimer?.cancel();
    super.dispose();
  }

  Future<void> _handlePickFile() async {
    try {
      final files = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['xlsx', 'xls', 'csv'],
      );

      if (files.isNotEmpty) {
        final picked = files.first;
        final bytes = await picked.readAsBytes();
        final fileSize = bytes.length;
        final sizeFormatted = _formatBytes(fileSize);

        final preCheck = await FileAnalysisService.inspectFilePreChecksAsync(
          bytes: bytes,
          fileName: picked.name,
        );

        setState(() {
          _currentFile = _currentFile.copyWith(
            name: picked.name,
            size: sizeFormatted,
            fileType: picked.extension?.toUpperCase() == 'CSV' ? 'CSV Document' : 'Excel Spreadsheet',
            rowCount: preCheck.rows,
            columnCount: preCheck.columns,
            encodingStatus: preCheck.encodingStatus,
            isEncodingValid: preCheck.isEncodingValid,
            fieldsMatchStatus: preCheck.fieldsMatchStatus,
            isFieldsMatchValid: preCheck.isFieldsMatchValid,
            dataPurityPercentage: preCheck.dataPurityPercentage,
            progress: 0.0,
          );
          _uploadState = ImportUploadState.fileSelected;
        });
      } else {
        // If user canceled picker dialog, fallback to the default mock so they can explore
        if (_uploadState == ImportUploadState.idle) {
          setState(() {
            _currentFile = ImportFileModel.defaultMock();
            _uploadState = ImportUploadState.fileSelected;
          });
        }
      }
    } catch (_) {
      // In web or restricted sandbox, load the default mock file smoothly
      setState(() {
        _currentFile = ImportFileModel.defaultMock();
        _uploadState = ImportUploadState.fileSelected;
      });
    }
  }

  void _handleStartUpload() {
    _uploadTimer?.cancel();
    setState(() {
      _uploadState = ImportUploadState.uploading;
      _currentFile = _currentFile.copyWith(progress: 0.15, transferredSize: '0.36 MB');
    });

    // Animate progress smoothly to demonstrate live streaming
    _uploadTimer = Timer.periodic(const Duration(milliseconds: 300), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }

      setState(() {
        final newProgress = _currentFile.progress + 0.12;
        if (newProgress >= 1.0) {
          timer.cancel();
          _currentFile = _currentFile.copyWith(progress: 1.0, transferredSize: _currentFile.size);
          _uploadState = ImportUploadState.success;
        } else {
          final transferredMb = (2.4 * newProgress).toStringAsFixed(2);
          _currentFile = _currentFile.copyWith(
            progress: newProgress,
            transferredSize: '$transferredMb MB',
          );
        }
      });
    });
  }

  void _handleCancelUpload() {
    _uploadTimer?.cancel();
    setState(() {
      _uploadState = ImportUploadState.fileSelected;
    });
  }

  void _handleResetToIdle() {
    _uploadTimer?.cancel();
    setState(() {
      _uploadState = ImportUploadState.idle;
    });
  }

  void _handleProceedToProcessing() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => DashboardScreen(file: _currentFile),
      ),
    );
  }

  void _handleSimulateState(ImportUploadState targetState) {
    _uploadTimer?.cancel();
    setState(() {
      _uploadState = targetState;
      if (targetState == ImportUploadState.uploading) {
        _currentFile = _currentFile.copyWith(
          progress: 0.81,
          transferredSize: '1.87 MB',
        );
      }
    });
  }

  String _formatBytes(int bytes) {
    if (bytes <= 0) return '2.4 MB';
    if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    }
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveLayout(
      mobile: FileImportMobileView(
        uploadState: _uploadState,
        currentFile: _currentFile,
        onPickFile: _handlePickFile,
        onStartUpload: _handleStartUpload,
        onCancelUpload: _handleCancelUpload,
        onProceedToProcessing: _handleProceedToProcessing,
        onResetToIdle: _handleResetToIdle,
        onSimulateStateChange: _handleSimulateState,
      ),
      web: FileImportWebView(
        uploadState: _uploadState,
        currentFile: _currentFile,
        onPickFile: _handlePickFile,
        onStartUpload: _handleStartUpload,
        onCancelUpload: _handleCancelUpload,
        onProceedToProcessing: _handleProceedToProcessing,
        onResetToIdle: _handleResetToIdle,
        onSimulateStateChange: _handleSimulateState,
      ),
    );
  }
}
