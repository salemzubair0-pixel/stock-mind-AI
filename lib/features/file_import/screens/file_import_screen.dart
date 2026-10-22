import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

import '../../../core/models/import_file_model.dart';
import '../../../core/models/upload_state.dart';
import '../../../core/responsive/responsive_layout.dart';
import '../../../core/services/backend_api_service.dart';
import '../../../core/services/device_file_scanner.dart';
import '../../../core/services/file_bytes_reader.dart';
import '../../../core/services/file_analysis_service.dart';
import '../../dashboard/widgets/dashboard_screen.dart';
import 'file_import_mobile_view.dart';
import 'file_import_web_view.dart';

class FileImportScreen extends StatefulWidget {
  /// Can be disabled by widget tests to avoid a real network request at startup.
  final bool checkBackendOnStart;

  const FileImportScreen({super.key, this.checkBackendOnStart = true});

  @override
  State<FileImportScreen> createState() => _FileImportScreenState();
}

class _FileImportScreenState extends State<FileImportScreen>
    with WidgetsBindingObserver {
  static const MethodChannel _intentChannel = MethodChannel(
    'com.example.stockmind_ai/intent',
  );

  ImportUploadState _uploadState = ImportUploadState.idle;
  ImportFileModel _currentFile = ImportFileModel.empty();
  ImportFileModel? _selectedFileModel;

  List<int>? _selectedBytes;
  String? _selectedFileName;
  String? _backendFileId;

  http.Client? _uploadClient;
  int _operationToken = 0;

  bool _backendOnline = false;
  bool _backendChecked = false;
  bool _checkingBackend = false;
  String _backendStatusText = 'لم يتم فحص الاتصال بعد';

  bool _scanningDeviceFiles = false;
  List<DiscoveredFileItem> _discoveredFiles = const [];
  String? _incomingPathBeingRead;

  bool get _supportsAndroidFileImport =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _setupIntentChannel();

    // Delay platform, file-system, and network work until the first frame has
    // been rendered so the import screen appears immediately.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.checkBackendOnStart) _checkBackendHealth();
      if (_supportsAndroidFileImport) {
        _scanDeviceFiles();
        _checkInitialIntent();
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _operationToken++;
    _uploadClient?.close();
    _uploadClient = null;
    // Prevent a lingering native callback from trying to update this screen.
    if (!kIsWeb) {
      _intentChannel.setMethodCallHandler(null);
    }
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _supportsAndroidFileImport) {
      // Files dropped into the emulator or chosen in another app may become
      // visible after returning to StockMind. Also check for a new VIEW/SEND
      // intent delivered while this activity was paused.
      _scanDeviceFiles(forceRefresh: true);
      _checkInitialIntent();
    }
  }

  void _setupIntentChannel() {
    if (kIsWeb) return;

    _intentChannel.setMethodCallHandler((call) async {
      if (call.method != 'onFileReceived') return;

      final data = call.arguments;
      if (data is! Map) return;

      final path = data['path']?.toString();
      final name = data['name']?.toString() ?? 'imported_file.xlsx';
      if (path == null || path.trim().isEmpty) return;

      await _loadAndStageFilePath(path, name);
    });
  }

  Future<void> _checkInitialIntent() async {
    if (kIsWeb || !_supportsAndroidFileImport) return;

    try {
      final value = await _intentChannel.invokeMethod<dynamic>(
        'getIncomingFile',
      );
      if (value is! Map) return;

      final path = value['path']?.toString();
      final name = value['name']?.toString() ?? 'imported_file.xlsx';
      if (path == null || path.trim().isEmpty) return;

      await _loadAndStageFilePath(path, name);
    } on MissingPluginException {
      // The app may run on a desktop target where the Android channel does
      // not exist. The regular system picker remains available in that case.
    } on PlatformException catch (error) {
      if (mounted) {
        _showMessage('تعذر استقبال الملف من Android: ${error.message ?? error.code}');
      }
    } catch (error) {
      if (mounted) _showMessage('تعذر فحص الملف الوارد: ${_readableError(error)}');
    }
  }

  Future<void> _loadAndStageFilePath(String path, String fileName) async {
    if (kIsWeb || !_supportsAndroidFileImport) return;
    if (_uploadState == ImportUploadState.uploading) {
      _showMessage('انتظر انتهاء الرفع الحالي قبل استيراد ملف آخر.');
      return;
    }
    if (_incomingPathBeingRead == path) return;

    _incomingPathBeingRead = path;
    try {
      if (!await localFileExists(path)) {
        throw Exception('الملف الوارد لم يعد متاحًا على الجهاز.');
      }

      final bytes = await readFileBytes(path);
      await _stageFileBytes(bytes: bytes, fileName: fileName);
    } catch (error) {
      if (mounted) {
        _showMessage(
          'تعذرت قراءة الملف الذي أُرسل إلى التطبيق. استخدم «اختيار الملف» لفتحه من مدير ملفات Android. ${_readableError(error)}',
        );
      }
    } finally {
      _incomingPathBeingRead = null;
    }
  }

  Future<void> _checkBackendHealth() async {
    if (_checkingBackend) return;
    if (mounted) {
      setState(() {
        _checkingBackend = true;
      });
    }

    try {
      final health = await BackendApiService.checkHealth();
      if (!mounted) return;
      setState(() {
        _backendOnline = health['online'] == true;
        _backendStatusText = health['message']?.toString() ?? '';
        _backendChecked = true;
        _checkingBackend = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _backendOnline = false;
        _backendStatusText = _readableError(error);
        _backendChecked = true;
        _checkingBackend = false;
      });
    }
  }

  Future<void> _scanDeviceFiles({bool forceRefresh = false}) async {
    if (!_supportsAndroidFileImport || _scanningDeviceFiles) return;

    setState(() => _scanningDeviceFiles = true);
    try {
      final files = await DeviceFileScanner.scanDeviceFiles(
        forceRefresh: forceRefresh,
      );
      if (!mounted) return;
      setState(() => _discoveredFiles = files);
    } catch (_) {
      // Android storage access is restricted on some OS versions. Do not fail
      // the import screen; the system file picker is the safe fallback.
      if (mounted) setState(() => _discoveredFiles = const []);
    } finally {
      if (mounted) setState(() => _scanningDeviceFiles = false);
    }
  }

  Future<void> _handlePickFile() async {
    if (_uploadState == ImportUploadState.uploading) return;

    try {
      final files = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['xlsx', 'xls', 'csv'],
      );

      // Cancelling the picker leaves the current screen and selection alone.
      if (files.isEmpty) return;

      final picked = files.first;
      final bytes = await picked.readAsBytes();
      await _stageFileBytes(
        bytes: bytes,
        fileName: picked.name,
        extension: picked.extension,
      );
    } catch (error) {
      if (!mounted) return;
      _showMessage(_readableError(error));
    }
  }

  /// Shared import path for the system picker, browser drag-and-drop, Android
  /// file intents, and files discovered in emulator storage.
  Future<void> _handleDroppedFile(List<int> bytes, String fileName) async {
    if (_uploadState == ImportUploadState.uploading) return;
    try {
      await _stageFileBytes(bytes: bytes, fileName: fileName);
    } catch (error) {
      if (mounted) _showMessage(_readableError(error));
    }
  }

  Future<void> _handleSelectDiscoveredFile(DiscoveredFileItem file) async {
    if (_uploadState == ImportUploadState.uploading) return;
    try {
      final bytes = await file.readBytes();
      await _stageFileBytes(bytes: bytes, fileName: file.cleanFileName);
    } catch (error) {
      if (!mounted) return;
      _showMessage(
        'لم يتمكن Android من قراءة هذا المسار مباشرة. اضغط «اختيار الملف» وافتح الملف من مدير الملفات. ${_readableError(error)}',
      );
    }
  }

  Future<void> _stageFileBytes({
    required List<int> bytes,
    required String fileName,
    String? extension,
  }) async {
    if (bytes.isEmpty) {
      throw Exception('الملف فارغ أو تعذرت قراءة محتواه.');
    }

    final cleanName = _cleanFileName(fileName);
    final providedExtension = extension?.trim();
    final ext = (providedExtension == null || providedExtension.isEmpty
            ? _extensionOf(cleanName)
            : providedExtension)
        .toLowerCase();
    if (!const {'xlsx', 'xls', 'csv'}.contains(ext)) {
      throw Exception(
        'صيغة الملف غير مدعومة. الصيغ المدعومة هي Excel (.xlsx, .xls) وCSV (.csv).',
      );
    }

    final preCheck = await FileAnalysisService.inspectFilePreChecksAsync(
      bytes: bytes,
      fileName: cleanName,
    );
    if (!mounted) return;

    final selectedFile = ImportFileModel.empty().copyWith(
      name: cleanName,
      size: _formatBytes(bytes.length),
      fileType: ext == 'csv' ? 'CSV Document' : 'Excel Spreadsheet',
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
      _selectedFileName = cleanName;
      _selectedFileModel = selectedFile;
      _currentFile = selectedFile;
      _backendFileId = null;
      _uploadState = ImportUploadState.fileSelected;
    });
  }

  Future<void> _handleStartUpload() async {
    if (_uploadState == ImportUploadState.uploading) return;

    final bytes = _selectedBytes;
    final fileName = _selectedFileName;
    final selectedFile = _selectedFileModel;
    if (bytes == null || bytes.isEmpty || fileName == null || selectedFile == null) {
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
      // Upload must return a real backend file ID before we enable analysis.
      final uploaded = await BackendApiService.uploadFile(
        bytes: bytes,
        fileName: fileName,
        client: client,
      );
      if (!mounted || token != _operationToken) return;
      if (uploaded.fileId.isEmpty) {
        throw Exception('لم يُرجع الخادم معرّف الملف.');
      }

      final uploadedSize = uploaded.size > 0 ? uploaded.size : bytes.length;
      setState(() {
        _backendFileId = uploaded.fileId;
        _uploadState = ImportUploadState.success;
        _currentFile = selectedFile.copyWith(
          name: uploaded.filename.isNotEmpty ? uploaded.filename : fileName,
          size: _formatBytes(uploadedSize),
          rowCount: uploaded.rows > 0 ? uploaded.rows : selectedFile.rowCount,
          columnCount: uploaded.columnsCount > 0
              ? uploaded.columnsCount
              : selectedFile.columnCount,
          progress: 1,
          transferredSize: _formatBytes(uploadedSize),
          speed: '—',
          remainingTime: 'اكتمل الرفع',
          completedChunks: 1,
          totalChunks: 1,
        );
      });
    } catch (error) {
      if (!mounted || token != _operationToken) return;
      final readableError = _readableError(error);
      setState(() {
        _uploadState = ImportUploadState.error;
        _currentFile = selectedFile.copyWith(
          progress: 0,
          transferredSize: '0 B',
          speed: '—',
          remainingTime: 'فشل الرفع',
          errorCode: readableError,
          // HTTP does not expose real transferred-byte progress here, so do not
          // display a fabricated stop percentage when the request fails.
          timeoutSeconds: readableError.contains('مهلة') ? 240 : null,
          lostPackets: null,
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
        if (_selectedFileModel != null) _currentFile = _selectedFileModel!;
      });
      return;
    }

    // Closing the client stops this request; the token discards a late result.
    _operationToken++;
    final client = _uploadClient;
    _uploadClient = null;
    client?.close();

    if (!mounted) return;
    setState(() {
      _uploadState = ImportUploadState.fileSelected;
      if (_selectedFileModel != null) _currentFile = _selectedFileModel!;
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
          'أُعيد ضبط الشاشة، لكن تعذّر تأكيد حذف الملف من الخادم.',
        );
      }
    }
    if (_supportsAndroidFileImport) _scanDeviceFiles(forceRefresh: true);
  }

  void _handleProceedToProcessing() {
    if (_uploadState != ImportUploadState.success ||
        _backendFileId == null ||
        _backendFileId!.isEmpty) {
      _showMessage('ارفع الملف بنجاح إلى الخادم قبل المتابعة.');
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => DashboardScreen(
          file: _currentFile,
          fileId: _backendFileId!,
        ),
      ),
    );
  }

  void _handleSimulateState(ImportUploadState targetState) {
    if (_uploadClient != null) return;
    if (targetState == ImportUploadState.idle) {
      _handleResetToIdle();
      return;
    }
    if (targetState == ImportUploadState.uploading ||
        targetState == ImportUploadState.success) {
      _showMessage(
        'هذه حالة للمعاينة فقط. استخدم زر الرفع لتنفيذ عملية حقيقية.',
      );
      return;
    }
    setState(() => _uploadState = targetState);
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  String _readableError(Object error) {
    final original = error.toString();
    final message = original.startsWith('Exception: ')
        ? original.substring('Exception: '.length)
        : original;
    final lower = message.toLowerCase();

    if (kIsWeb &&
        (lower.contains('xmlhttprequest') ||
            lower.contains('clientexception') ||
            lower.contains('cors') ||
            lower.contains('failed to fetch'))) {
      return 'منع المتصفح الاتصال بخادم الرفع. لا يمكن تجاوز CORS من Flutter وحده؛ تحقق من إعدادات CORS في Django للسماح بعنوان موقع الويب الحالي ثم أعد المحاولة.';
    }
    if (lower.contains('socketexception') || lower.contains('network is unreachable')) {
      return 'تعذر الاتصال بالشبكة. تحقق من الإنترنت ثم أعد المحاولة.';
    }
    return message;
  }

  String _cleanFileName(String fileName) {
    final decoded = DeviceFileScanner.cleanFileName(fileName.trim());
    final normalized = decoded.replaceAll('\\', '/');
    final baseName = normalized.split('/').last.trim();
    return baseName.isEmpty ? 'imported_file' : baseName;
  }

  String _extensionOf(String fileName) {
    final index = fileName.lastIndexOf('.');
    return index < 0 || index == fileName.length - 1
        ? ''
        : fileName.substring(index + 1).toLowerCase();
  }

  String _formatBytes(int bytes) {
    if (bytes <= 0) return '0 B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  @override
  Widget build(BuildContext context) {
    final androidFilesAvailable = _supportsAndroidFileImport;

    return ResponsiveLayout(
      mobile: FileImportMobileView(
        uploadState: _uploadState,
        currentFile: _currentFile,
        onPickFile: _handlePickFile,
        onFileDropped: _handleDroppedFile,
        onStartUpload: _handleStartUpload,
        onCancelUpload: _handleCancelUpload,
        onProceedToProcessing: _handleProceedToProcessing,
        onResetToIdle: _handleResetToIdle,
        onSimulateStateChange: _handleSimulateState,
        backendOnline: _backendOnline,
        backendChecked: _backendChecked,
        checkingBackend: _checkingBackend,
        backendStatusText: _backendStatusText,
        onRefreshBackendStatus: _checkBackendHealth,
        showDeviceFiles: androidFilesAvailable,
        discoveredFiles: _discoveredFiles,
        scanningDeviceFiles: _scanningDeviceFiles,
        onRefreshDeviceFiles: () => _scanDeviceFiles(forceRefresh: true),
        onSelectDiscoveredFile: _handleSelectDiscoveredFile,
      ),
      web: FileImportWebView(
        uploadState: _uploadState,
        currentFile: _currentFile,
        onPickFile: _handlePickFile,
        onFileDropped: _handleDroppedFile,
        onStartUpload: _handleStartUpload,
        onCancelUpload: _handleCancelUpload,
        onProceedToProcessing: _handleProceedToProcessing,
        onResetToIdle: _handleResetToIdle,
        onSimulateStateChange: _handleSimulateState,
        backendOnline: _backendOnline,
        backendChecked: _backendChecked,
        checkingBackend: _checkingBackend,
        backendStatusText: _backendStatusText,
        onRefreshBackendStatus: _checkBackendHealth,
        showDeviceFiles: androidFilesAvailable,
        discoveredFiles: _discoveredFiles,
        scanningDeviceFiles: _scanningDeviceFiles,
        onRefreshDeviceFiles: () => _scanDeviceFiles(forceRefresh: true),
        onSelectDiscoveredFile: _handleSelectDiscoveredFile,
      ),
    );
  }
}
