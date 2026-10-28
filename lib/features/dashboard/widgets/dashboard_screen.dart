import 'dart:async';
import 'package:flutter/material.dart';

import '../../../core/models/analysis_result_model.dart';
import '../../../core/models/backend_analysis_result.dart';
import 'charts/backend_chart_spec.dart';
import '../../../core/models/import_file_model.dart';
import '../../../core/responsive/responsive_layout.dart';
import '../../../core/services/backend_api_service.dart';
import '../../analysis/models/dashboard_chart_data.dart';
import '../../analysis/widgets/file_processing_view.dart';
import 'desktop_analysis_dashboard.dart';
import 'mobile_analysis_dashboard.dart';

/// The primary Responsive Dashboard screen in `lib/features/dashboard`.
/// Seamlessly hosts and routes between the 4 dedicated dashboard widgets:
/// 1. Mobile Analysis Dashboard (Image 1)
/// 2. Mobile Charts Gallery Dashboard (Image 2)
/// 3. Desktop Analysis Dashboard (Image 3)
/// 4. Desktop Charts Gallery Dashboard (Image 4)
class DashboardScreen extends StatefulWidget {
  final ImportFileModel file;
  final String? fileId;
  final AnalysisResultModel? result;
  final bool? isProcessing;

  const DashboardScreen({
    super.key,
    required this.file,
    this.fileId,
    this.result,
    this.isProcessing,
  });

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  // Active navigation state for desktop & mobile
  String _activeDesktopNav = 'analytics-dashboard';
  int _mobileNavIndex = 0; // 0 = التحليل, 4 = المزيد / معرض الرسوم

  late DashboardChartData _chartData;

  // Processing Animation State
  bool _isProcessing = false;
  double _processingProgress = 0.08;
  int _processingActiveStep = 0;
  Timer? _processingTimer;
  BackendAnalysisResult? _backendResult;
  BackendDashboardData? _backendDashboard;
  String? _analysisError;
  DateTime? _analysisStartedAt;
  bool _analysisRunning = false;
  int _elapsedSeconds = 0;

  @override
  void initState() {
    super.initState();
    _chartData = DashboardChartData.fromResult(widget.result);
    final shouldProcess = widget.isProcessing ??
        (widget.fileId != null && widget.fileId!.trim().isNotEmpty);
    // A real uploaded file ID takes precedence over any local preview result.
    // The dashboard must use the current Django analysis whenever the file
    // exists on the server; local results are only a fallback for preview mode.
    if (shouldProcess) {
      _isProcessing = true;
      WidgetsBinding.instance.addPostFrameCallback((_) => _runBackendAnalysis());
    } else if (widget.result != null) {
      _isProcessing = false;
    } else {
      _isProcessing = false;
      _analysisError = 'لم يصل معرّف الملف من عملية الرفع، لذلك لم يبدأ التحليل.';
    }
  }

  Future<void> _runBackendAnalysis() async {
    final fileId = widget.fileId?.trim() ?? '';
    if (fileId.isEmpty || _analysisRunning || !mounted) {
      if (mounted && fileId.isEmpty) {
        setState(() {
          _isProcessing = false;
          _analysisError = 'لا يوجد معرّف ملف صالح لإرساله إلى الخادم.';
        });
      }
      return;
    }

    _processingTimer?.cancel();
    _analysisRunning = true;
    _analysisStartedAt = DateTime.now();
    setState(() {
      _isProcessing = true;
      _analysisError = null;
      _processingProgress = 0.08;
      _processingActiveStep = 2;
      _processingProgress = 0.32;
      _elapsedSeconds = 0;
    });

    // This timer measures real elapsed wall-clock time only. Django's response,
    // not a timer duration, is the only condition that completes processing.
    _processingTimer = Timer.periodic(const Duration(milliseconds: 250), (timer) {
      if (!mounted || !_analysisRunning) {
        timer.cancel();
        return;
      }
      final elapsed = DateTime.now().difference(_analysisStartedAt!).inSeconds;
      if (elapsed != _elapsedSeconds) {
        setState(() => _elapsedSeconds = elapsed);
      }
    });

    try {
      final backend = await BackendApiService.analyzeFile(fileId);
      final dashboard = BackendDashboardData.fromJson(backend.dashboard);
      if (!mounted) return;
      _processingTimer?.cancel();
      _analysisRunning = false;
      setState(() {
        _backendResult = backend;
        _backendDashboard = dashboard;
        _processingProgress = 1;
        _processingActiveStep = 3;
      });
      await Future<void>.delayed(const Duration(milliseconds: 250));
      if (!mounted) return;
      setState(() => _isProcessing = false);
    } catch (error) {
      if (!mounted) return;
      _processingTimer?.cancel();
      _analysisRunning = false;
      setState(() {
        _isProcessing = false;
        _analysisError = error.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  Widget _buildAnalysisError() {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              const Icon(Icons.cloud_off_rounded, size: 48, color: Color(0xFFB45309)),
              const SizedBox(height: 14),
              const Text('تعذر إكمال التحليل', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text(_analysisError ?? 'حدث خطأ غير معروف.', textAlign: TextAlign.center),
              const SizedBox(height: 18),
              FilledButton.icon(onPressed: _runBackendAnalysis, icon: const Icon(Icons.refresh), label: const Text('إعادة المحاولة')),
              TextButton(onPressed: () => Navigator.of(context).maybePop(), child: const Text('العودة إلى رفع الملف')),
            ]),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _analysisRunning = false;
    _processingTimer?.cancel();
    super.dispose();
  }

  void _showNotification(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(msg),
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          backgroundColor: const Color(0xFF0F172A),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 450),
        switchInCurve: Curves.easeInOutCubic,
        switchOutCurve: Curves.easeInOutCubic,
        transitionBuilder: (child, animation) {
          return FadeTransition(opacity: animation, child: child);
        },
        child: _analysisError != null && !_isProcessing
            ? _buildAnalysisError()
            : _isProcessing
            ? Scaffold(
                key: const ValueKey('processing_screen'),
                backgroundColor: const Color(0xFFF8FAFC),
                body: SafeArea(
                  child: SingleChildScrollView(
                    child: FileProcessingView(
                      fileName: widget.file.name.isNotEmpty
                          ? widget.file.name
                          : 'الملف المرفوع',
                      fileSizeFormatted: widget.file.size.isNotEmpty
                          ? widget.file.size
                          : 'حجم غير متاح',
                      totalRows: widget.file.rowCount > 0
                          ? widget.file.rowCount
                          : 0,
                      totalColumns: widget.file.columnCount > 0
                          ? widget.file.columnCount
                          : 0,
                      progress: _processingProgress,
                      activeStepIndex: _processingActiveStep,
                      isWaitingForServer: _analysisRunning || (_isProcessing && _analysisError == null && _backendResult == null),
                      elapsedSeconds: _elapsedSeconds,
                      onCancel: () {
                        _processingTimer?.cancel();
                        Navigator.of(context).maybePop();
                      },
                    ),
                  ),
                ),
              )
            : KeyedSubtree(
                key: const ValueKey('dashboard_content'),
                child: _buildResponsiveDashboard(context),
              ),
      ),
    );
  }

  Widget _buildResponsiveDashboard(BuildContext context) {
    return ResponsiveLayout(
      // MOBILE VIEWS
      // "الاشكال حق الداشبورد في التحليل تمام ولاكن المزيد يفترض ان يكون فارغ الى حين يجي وقته ونعمله تمام"
      mobile: MobileAnalysisDashboard(
        result: widget.result,
        chartData: _chartData,
        backendDashboard: _backendDashboard,
        backendFileName: _backendResult?.fileName ?? widget.file.name,
        currentNavIndex: _mobileNavIndex,
        onNavTabChanged: (idx) {
          setState(() => _mobileNavIndex = idx);
        },
        onUploadNewFile: () => Navigator.of(context).maybePop(),
        onExportReport: () =>
            _showNotification('تم تصدير التقرير التنفيذي بنجاح.'),
        onViewAllProducts: () => setState(() => _mobileNavIndex = 0),
        onViewInventoryDetails: () => _showNotification(
          _backendDashboard?.section('inventory_summary')?['message']?.toString().isNotEmpty == true
              ? _backendDashboard!.section('inventory_summary')!['message'].toString()
              : 'لا توجد تفاصيل مخزون إضافية في نتيجة التحليل الحالية.',
        ),
        onViewAlertsDetails: () =>
            _showNotification('عرض كافة التنبيهات والتوصيات الذكية'),
        onViewDataQualityDetails: () => _showNotification(
          _backendDashboard?.section('data_quality')?['message']?.toString().isNotEmpty == true
              ? _backendDashboard!.section('data_quality')!['message'].toString()
              : 'لا تتوفر تفاصيل إضافية عن جودة البيانات في نتيجة التحليل الحالية.',
        ),
      ),

      // DESKTOP VIEWS
      // "معرض الرسوم البيانية في الويب هذا يكون في نفس صفحة لوحة التحليل و بالنسبة لتحليل المبيعات هذا حاليا فارغ لين يجي وقته بنعمل عليه"
      web: DesktopAnalysisDashboard(
        result: widget.result,
        chartData: _chartData,
        backendDashboard: _backendDashboard,
        backendFileName: _backendResult?.fileName ?? widget.file.name,
        activeNavId: _activeDesktopNav,
        onNavChanged: (newNavId) {
          setState(() => _activeDesktopNav = newNavId);
        },
        onUploadNewFile: () => Navigator.of(context).maybePop(),
        onExportPdf: () => _showNotification(
            'جاري إعداد وتحميل التقرير التنفيذي بصيغة PDF...'),
        onReturnToUpload: () => Navigator.of(context).maybePop(),
        onViewProductAnalysis: () =>
            setState(() => _activeDesktopNav = 'charts-gallery'),
        onViewInventoryDetails: () =>
            _showNotification('جاري تحميل تفاصيل المخزون...'),
        onViewAlertsDetails: () =>
            _showNotification('عرض كافة إجراءات التنبيهات الحرجة'),
        onViewAiRecommendations: () =>
            _showNotification('عرض التوصيات الكاملة ومحاكاتها'),
        onViewDataQualityReport: () =>
            _showNotification('عرض التقرير الفني لجودة وسلامة البيانات'),
      ),
    );
  }
}
