import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../../../core/models/import_file_model.dart';
import '../../../core/models/upload_state.dart';
import '../../../core/responsive/responsive_layout.dart';
import '../../../core/services/backend_api_service.dart';
import '../../../core/services/file_analysis_service.dart';
import '../../dashboard/widgets/dashboard_screen.dart';
import 'file_import_mobile_view.dart';
import 'file_import_web_view.dart';

class FileImportScreen extends StatefulWidget {
  const FileImportScreen({super.key});

  @override
  State<FileImportScreen> createState() => _FileImportScreenState();
}

class _FileImportScreenState extends State<FileImportScreen> {
  ImportUploadState _uploadState = ImportUploadState.idle;
  ImportFileModel _currentFile = ImportFileModel.empty();

  ImportFileModel? _selectedFileModel;

  List<int>? _selectedBytes;
  String? _selectedFileName;
  String? _backendFileId;

  http.Client? _uploadClient;
  int _operationToken = 0;

  @override
  void dispose() {
    _operationToken++;
    _uploadClient?.close();
    _uploadClient = null;
    super.dispose();
  }

  Future<void> _handlePickFile() async {
    if (_uploadState == ImportUploadState.uploading) return;

    try {
      // أبقينا استدعاء FilePicker كما هو في الكود الأصلي.
      final files = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['xlsx', 'xls', 'csv'],
      );

      // إلغاء الاختيار لا ينشئ ملفًا تجريبيًا.
      if (files.isEmpty) return;

      final picked = files.first;
      final bytes = await picked.readAsBytes();

      if (bytes.isEmpty) {
        throw Exception('الملف فارغ أو تعذرت قراءة محتواه.');
      }

      final preCheck = await FileAnalysisService.inspectFilePreChecksAsync(
        bytes: bytes,
        fileName: picked.name,
      );

      if (!mounted) return;

      final selectedFile = ImportFileModel.empty().copyWith(
        name: picked.name,
        size: _formatBytes(bytes.length),
        fileType: picked.extension?.toUpperCase() == 'CSV'
            ? 'CSV Document'
            : 'Excel Spreadsheet',
        rowCount: preCheck.rows,
        columnCount: preCheck.columns,
        encoding: preCheck.encodingStatus,
        encodingStatus: preCheck.encodingStatus,
        isEncodingValid: preCheck.isEncodingValid,
        fieldsMatchStatus: preCheck.fieldsMatchStatus,
        isFieldsMatchValid: preCheck.isFieldsMatchValid,
        encryptionStandard: preCheck.sha256Hash.isEmpty
            ? 'غير محدد'
            : 'بصمة SHA-256 محلية',
        matrixRecords: preCheck.rows,
        dataPurityPercentage: preCheck.dataPurityPercentage,
        columns: preCheck.detectedHeaders
            .take(5)
            .map(
              (header) =>
                  DiscoveredColumn(name: header, icon: '#', type: 'Detected'),
            )
            .toList(),
        additionalColumnsCount: preCheck.detectedHeaders.length > 5
            ? preCheck.detectedHeaders.length - 5
            : 0,
        progress: 0,
        speed: '—',
        remainingTime: '—',
        transferredSize: '0 B',
        completedChunks: 0,
        totalChunks: 1,
      );

      setState(() {
        _selectedBytes = bytes;
        _selectedFileName = picked.name;
        _selectedFileModel = selectedFile;
        _currentFile = selectedFile;
        _backendFileId = null;
        _uploadState = ImportUploadState.fileSelected;
      });
    } catch (error) {
      if (!mounted) return;
      _showMessage(_readableError(error));
    }
  }

  Future<void> _handleStartUpload() async {
    if (_uploadState == ImportUploadState.uploading) return;

    final bytes = _selectedBytes;
    final fileName = _selectedFileName;
    final selectedFile = _selectedFileModel;

    if (bytes == null ||
        bytes.isEmpty ||
        fileName == null ||
        selectedFile == null) {
      _showMessage('اختر ملف CSV أو Excel أولًا.');
      return;
    }

    final token = ++_operationToken;
    final client = http.Client();
    _uploadClient = client;

    setState(() {
      _uploadState = ImportUploadState.uploading;
      _currentFile = selectedFile.copyWith(
        progress: 0,
        transferredSize: 'جارٍ رفع الملف...',
        speed: '—',
        remainingTime: 'بانتظار استجابة الخادم',
        completedChunks: 0,
        totalChunks: 1,
      );
    });

    try {
      // رفع حقيقي إلى Django باستخدام دالة الخدمة الموجودة.
      final uploaded = await BackendApiService.uploadFile(
        bytes: bytes,
        fileName: fileName,
        client: client,
      );

      if (!mounted || token != _operationToken) return;

      if (uploaded.fileId.isEmpty) {
        throw Exception('لم يُرجع الخادم معرّف الملف.');
      }

      setState(() {
        _backendFileId = uploaded.fileId;
        _uploadState = ImportUploadState.success;

        _currentFile = selectedFile.copyWith(
          name: uploaded.filename.isNotEmpty ? uploaded.filename : fileName,
          size: _formatBytes(uploaded.size > 0 ? uploaded.size : bytes.length),

          rowCount: uploaded.rows,
          columnCount: uploaded.columnsCount,
          progress: 1,
          transferredSize: _formatBytes(
            uploaded.size > 0 ? uploaded.size : bytes.length,
          ),
          speed: '—',
          remainingTime: 'اكتمل الرفع',
          completedChunks: 1,
          totalChunks: 1,
        );
      });
    } catch (error) {
      if (!mounted || token != _operationToken) return;

      setState(() {
        _uploadState = ImportUploadState.error;
        _currentFile = selectedFile.copyWith(
          progress: 0,
          transferredSize: '0 B',
          speed: '—',
          remainingTime: 'فشل الرفع',
          errorCode: _readableError(error),
          stoppedAtPercentage: 0,
          timeoutSeconds: 240,
          lostPackets: 0,
        );
      });
    } finally {
      if (identical(_uploadClient, client)) {
        _uploadClient = null;
        client.close();
      }
    }
  }

  void _handleCancelUpload() {
    if (_uploadState != ImportUploadState.uploading) {
      setState(() {
        _uploadState = _selectedBytes == null
            ? ImportUploadState.idle
            : ImportUploadState.fileSelected;

        if (_selectedFileModel != null) {
          _currentFile = _selectedFileModel!;
        }
      });
      return;
    }

    // إلغاء طلب الرفع الجاري وعدم قبول نتيجته بعد الإلغاء.
    _operationToken++;

    final client = _uploadClient;
    _uploadClient = null;
    client?.close();

    if (!mounted) return;

    setState(() {
      _uploadState = ImportUploadState.fileSelected;

      if (_selectedFileModel != null) {
        _currentFile = _selectedFileModel!;
      }
    });
  }

  Future<void> _handleResetToIdle() async {
    if (_uploadClient != null) {
      _operationToken++;
      _uploadClient?.close();
      _uploadClient = null;
    }

    final uploadedFileId = _backendFileId;

    setState(() {
      _selectedBytes = null;
      _selectedFileName = null;
      _selectedFileModel = null;
      _backendFileId = null;

      _currentFile = ImportFileModel.empty();

      _uploadState = ImportUploadState.idle;
    });

    if (uploadedFileId != null && uploadedFileId.isNotEmpty) {
      final deleted = await BackendApiService.deleteFile(uploadedFileId);

      if (!deleted && mounted) {
        _showMessage(
          'تمت إعادة ضبط الشاشة، لكن تعذّر تأكيد حذف الملف من الخادم.',
        );
      }
    }
  }

  void _handleProceedToProcessing() {
    // نحافظ على استدعاء الشاشة الأصلي دون تغيير.
    if (_uploadState != ImportUploadState.success ||
        _backendFileId == null ||
        _backendFileId!.isEmpty) {
      _showMessage('ارفع الملف بنجاح إلى الخادم قبل المتابعة.');

      return;
    }

    final uploadedFileId = _backendFileId!;

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => DashboardScreen(
          file: _currentFile,
          fileId: uploadedFileId,
        ),
      ),
    );
  }

  // إبقاء callback المستخدم لمعاينة حالات التصميم.
  // هذا لا يمثل عملية رفع حقيقية.
  void _handleSimulateState(ImportUploadState targetState) {
    if (_uploadClient != null) return;

    if (targetState == ImportUploadState.idle) {
      _handleResetToIdle();
      return;
    }

    if (targetState == ImportUploadState.uploading ||
        targetState == ImportUploadState.success) {
      _showMessage(
        'هذه حالة تجريبية. استخدم زر الرفع لتنفيذ العملية الحقيقية.',
      );
      return;
    }

    setState(() {
      _uploadState = targetState;
    });
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  String _readableError(Object error) {
    final message = error.toString();

    return message.startsWith('Exception: ')
        ? message.substring('Exception: '.length)
        : message;
  }

  String _formatBytes(int bytes) {
    if (bytes <= 0) return '0 B';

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

// import 'package:http/http.dart' as http;

// import '../../../core/services/backend_api_service.dart';
// import '../../analysis/screens/backend_results_screen.dart';


// import 'package:file_picker/file_picker.dart';
// import 'package:flutter/material.dart';
// import '../../../core/models/import_file_model.dart';
// import '../../../core/models/upload_state.dart';
// import '../../../core/responsive/responsive_layout.dart';
// import '../../../core/services/file_analysis_service.dart';
// import '../../dashboard/screens/dashboard_screen.dart';
// import 'file_import_mobile_view.dart';
// import 'file_import_web_view.dart';

// class FileImportScreen extends StatefulWidget {
//   const FileImportScreen({super.key});

//   @override
//   State<FileImportScreen> createState() => _FileImportScreenState();
// }

// class _FileImportScreenState extends State<FileImportScreen> {
//   ImportUploadState _uploadState = ImportUploadState.idle;
//   ImportFileModel _currentFile = ImportFileModel.defaultMock();
//   // Timer? _uploadTimer;

//   @override
//   void dispose() {
//     // _uploadTimer?.cancel();
//     super.dispose();
//   }

//   Future<void> _handlePickFile() async {
//     try {
//       final files = await FilePicker.pickFiles(
//         type: FileType.custom,
//         allowedExtensions: ['xlsx', 'xls', 'csv'],
//       );

//       if (files.isNotEmpty) {
//         final picked = files.first;
//         final bytes = await picked.readAsBytes();
//         final fileSize = bytes.length;
//         final sizeFormatted = _formatBytes(fileSize);

//         final preCheck = await FileAnalysisService.inspectFilePreChecksAsync(
//           bytes: bytes,
//           fileName: picked.name,
//         );

//         setState(() {
//           _currentFile = _currentFile.copyWith(
//             name: picked.name,
//             size: sizeFormatted,
//             fileType: picked.extension?.toUpperCase() == 'CSV' ? 'CSV Document' : 'Excel Spreadsheet',
//             rowCount: preCheck.rows,
//             columnCount: preCheck.columns,
//             encodingStatus: preCheck.encodingStatus,
//             isEncodingValid: preCheck.isEncodingValid,
//             fieldsMatchStatus: preCheck.fieldsMatchStatus,
//             isFieldsMatchValid: preCheck.isFieldsMatchValid,
//             dataPurityPercentage: preCheck.dataPurityPercentage,
//             progress: 0.0,
//           );
//           _uploadState = ImportUploadState.fileSelected;
//         });
//       } else {
//         // If user canceled picker dialog, fallback to the default mock so they can explore
//         if (_uploadState == ImportUploadState.idle) {
//           setState(() {
//             _currentFile = ImportFileModel.defaultMock();
//             _uploadState = ImportUploadState.fileSelected;
//           });
//         }
//       }
//     } catch (_) {
//       // In web or restricted sandbox, load the default mock file smoothly
//       setState(() {
//         _currentFile = ImportFileModel.defaultMock();
//         _uploadState = ImportUploadState.fileSelected;
//       });
//     }
//   }

//   void _handleStartUpload() {
//     // _uploadTimer?.cancel();
//     setState(() {
//       _uploadState = ImportUploadState.uploading;
//       _currentFile = _currentFile.copyWith(progress: 0.15, transferredSize: '0.36 MB');
//     });

//     // Animate progress smoothly to demonstrate live streaming
//     // _uploadTimer = Timer.periodic(const Duration(milliseconds: 300), (timer) {
//     //   if (!mounted) {
//     //     timer.cancel();
//     //     return;
//     //   }

//     //   setState(() {
//     //     final newProgress = _currentFile.progress + 0.12;
//     //     if (newProgress >= 1.0) {
//     //       timer.cancel();
//     //       _currentFile = _currentFile.copyWith(progress: 1.0, transferredSize: _currentFile.size);
//     //       _uploadState = ImportUploadState.success;
//     //     } else {
//     //       final transferredMb = (2.4 * newProgress).toStringAsFixed(2);
//     //       _currentFile = _currentFile.copyWith(
//     //         progress: newProgress,
//     //         transferredSize: '$transferredMb MB',
//     //       );
//     //     }
//     //   });
//     // });
 
 
 
//   }

//   void _handleCancelUpload() {
//     // _uploadTimer?.cancel();
//     setState(() {
//       _uploadState = ImportUploadState.fileSelected;
//     });
//   }

//   void _handleResetToIdle() {
//     // _uploadTimer?.cancel();
//     setState(() {
//       _uploadState = ImportUploadState.idle;
//     });
//   }

//   void _handleProceedToProcessing() {
//     Navigator.of(context).push(
//       MaterialPageRoute(
//         builder: (_) => DashboardScreen(file: _currentFile),
//       ),
//     );
//   }

//   void _handleSimulateState(ImportUploadState targetState) {
//     _uploadTimer?.cancel();
//     setState(() {
//       _uploadState = targetState;
//       if (targetState == ImportUploadState.uploading) {
//         _currentFile = _currentFile.copyWith(
//           progress: 0.81,
//           transferredSize: '1.87 MB',
//         );
//       }
//     });
//   }

//   String _formatBytes(int bytes) {
//     if (bytes <= 0) return '2.4 MB';
//     if (bytes < 1024 * 1024) {
//       return '${(bytes / 1024).toStringAsFixed(1)} KB';
//     }
//     return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
//   }

//   @override
//   Widget build(BuildContext context) {
//     return ResponsiveLayout(
//       mobile: FileImportMobileView(
//         uploadState: _uploadState,
//         currentFile: _currentFile,
//         onPickFile: _handlePickFile,
//         onStartUpload: _handleStartUpload,
//         onCancelUpload: _handleCancelUpload,
//         onProceedToProcessing: _handleProceedToProcessing,
//         onResetToIdle: _handleResetToIdle,
//         onSimulateStateChange: _handleSimulateState,
//       ),
//       web: FileImportWebView(
//         uploadState: _uploadState,
//         currentFile: _currentFile,
//         onPickFile: _handlePickFile,
//         onStartUpload: _handleStartUpload,
//         onCancelUpload: _handleCancelUpload,
//         onProceedToProcessing: _handleProceedToProcessing,
//         onResetToIdle: _handleResetToIdle,
//         onSimulateStateChange: _handleSimulateState,
//       ),
//     );
//   }
// }
