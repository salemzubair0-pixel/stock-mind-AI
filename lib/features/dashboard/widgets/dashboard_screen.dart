import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../../core/models/backend_analysis_result.dart';
import '../../../core/models/import_file_model.dart';
import '../../../core/responsive/responsive_layout.dart';
import '../../../core/services/backend_api_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../analysis/widgets/file_processing_view.dart';
import '../screens/dashboard_sidebar.dart';

/// Dashboard that renders the visualization specification returned by Django.
/// Chart selection and chart data are owned by the backend, not hard-coded here.
class DashboardScreen extends StatefulWidget {
  final ImportFileModel file;

  /// Optional to keep the existing constructor compatible with older callers.
  /// The real upload flow supplies this server-side ID to load actual results.
  final String? fileId;

  const DashboardScreen({super.key, required this.file, this.fileId});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late Future<BackendAnalysisResult> _analysisFuture;

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final ScrollController _dashboardScrollController = ScrollController();
  final GlobalKey _overviewAnchor = GlobalKey();
  final GlobalKey _metricsAnchor = GlobalKey();
  final GlobalKey _chartsAnchor = GlobalKey();
  final Map<String, GlobalKey> _chartAnchorKeys = {};
  final Map<String, GlobalKey> _sectionAnchorKeys = {};
  String _activeNavigation = 'overview';

  static const List<Color> _chartColors = [
    AppTheme.primaryDark,
    AppTheme.accent,
    Color(0xFF3B82F6),
    Color(0xFFF59E0B),
    Color(0xFF8B5CF6),
    Color(0xFFEC4899),
    Color(0xFF14B8A6),
    Color(0xFF64748B),
  ];

  @override
  void initState() {
    super.initState();
    _analysisFuture = _fetchAnalysis();
  }

  @override
  void dispose() {
    _dashboardScrollController.dispose();
    super.dispose();
  }

  Future<BackendAnalysisResult> _fetchAnalysis() {
    final fileId = widget.fileId?.trim() ?? '';
    if (fileId.isEmpty) {
      return Future<BackendAnalysisResult>.error(
        StateError('لم يصل معرّف الملف المرفوع إلى شاشة التحليل.'),
      );
    }
    return BackendApiService.analyzeFile(fileId);
  }

  void _retryAnalysis() {
    setState(() {
      _analysisFuture = _fetchAnalysis();
    });
  }

  Map<String, dynamic> _asMap(Object? value) =>
      value is Map ? Map<String, dynamic>.from(value) : <String, dynamic>{};

  List<dynamic> _asList(Object? value) => value is List ? value : <dynamic>[];

  double? _asNumber(Object? value) {
    if (value is! num) return null;
    final number = value.toDouble();
    return number.isFinite ? number : null;
  }

  String _formatNumber(Object? value) {
    final number = _asNumber(value);
    if (number == null) return 'غير متاح';

    final formatted = number.abs() >= 1000000
        ? number.toStringAsFixed(number % 1 == 0 ? 0 : 1)
        : number.toStringAsFixed(number % 1 == 0 ? 0 : 2);
    final parts = formatted.split('.');
    final whole = parts.first.replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (_) => ',',
    );
    final sign = number < 0 ? '-' : '';
    return '$sign$whole${parts.length > 1 ? '.${parts[1]}' : ''}';
  }

  String _sourceLabel(Object? sourceValue) {
    final source = sourceValue?.toString() ?? '';
    if (source.contains('estimated')) return 'قيمة تقديرية';
    if (source == 'column_partial' || source.contains('partial')) {
      return 'بيانات جزئية';
    }
    if (source.isEmpty || source == 'unavailable') return 'غير متاح';
    return 'حسب البيانات المتاحة';
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop =
        MediaQuery.sizeOf(context).width >= ResponsiveLayout.tabletBreakpoint;

    return FutureBuilder<BackendAnalysisResult>(
      future: _analysisFuture,
      builder: (context, snapshot) {
        // The processing animation is full-screen until the real API response
        // arrives; the dashboard and its sidebar appear only after that.
        if (snapshot.connectionState == ConnectionState.waiting &&
            !snapshot.hasData) {
          return Directionality(
            textDirection: TextDirection.rtl,
            child: Scaffold(
              backgroundColor: const Color(0xFFF8FAFC),
              body: SafeArea(
                child: SingleChildScrollView(
                  child: FileProcessingView(
                    fileName: widget.file.name,
                    fileSizeFormatted: widget.file.size,
                    totalRows: widget.file.rowCount,
                    totalColumns: widget.file.columnCount,
                    progress: 0.92,
                    activeStepIndex: 3,
                    onCancel: () => Navigator.of(context).maybePop(),
                  ),
                ),
              ),
            ),
          );
        }

        return Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            key: _scaffoldKey,
            backgroundColor: AppTheme.background,
            appBar: isDesktop ? null : _buildMobileAppBar(),
            drawer: isDesktop
                ? null
                : Drawer(
                    width: math.min(
                      288.0,
                      MediaQuery.sizeOf(context).width * 0.88,
                    ),
                    child: _buildSidebar(snapshot.data),
                  ),
            body: isDesktop
                ? Row(
                    children: [
                      // RTL direction places the extracted fixed sidebar on the right.
                      SizedBox(width: 288, child: _buildSidebar(snapshot.data)),
                      Expanded(
                        child: Column(
                          children: [
                            _buildDesktopHeader(),
                            Expanded(child: _buildAnalysisBody(snapshot)),
                          ],
                        ),
                      ),
                    ],
                  )
                : _buildAnalysisBody(snapshot),
          ),
        );
      },
    );
  }

  PreferredSizeWidget _buildMobileAppBar() {
    return AppBar(
      backgroundColor: AppTheme.surface,
      automaticallyImplyLeading: false,
      leading: IconButton(
        tooltip: 'فتح قائمة التنقل',
        onPressed: () => _scaffoldKey.currentState?.openDrawer(),
        icon: const Icon(Icons.menu_rounded),
      ),
      titleSpacing: 0,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'لوحة التحليلات',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
          ),
          Text(
            widget.file.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 10, color: AppTheme.textSecondary),
          ),
        ],
      ),
      actions: [
        IconButton(
          tooltip: 'إعادة جلب التحليل',
          onPressed: _retryAnalysis,
          icon: const Icon(Icons.refresh_rounded),
        ),
      ],
    );
  }

  Widget _buildDesktopHeader() {
    return Container(
      height: 68,
      padding: const EdgeInsetsDirectional.only(start: 24, end: 22),
      decoration: BoxDecoration(
        color: AppTheme.surface.withValues(alpha: 0.98),
        border: const Border(
          bottom: BorderSide(color: AppTheme.border, width: 1),
        ),
        boxShadow: [
          BoxShadow(
            color: AppTheme.darkNavy.withValues(alpha: 0.025),
            blurRadius: 8,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: AppTheme.softBlue,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.description_outlined,
              size: 19,
              color: AppTheme.primaryDark,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'تحليل الملف الحالي',
                  style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                ),
                Text(
                  widget.file.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: BoxDecoration(
              color: AppTheme.softBlue,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: AppTheme.accent.withValues(alpha: 0.25),
              ),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.cloud_outlined,
                  size: 15,
                  color: AppTheme.primaryDark,
                ),
                SizedBox(width: 6),
                Text(
                  'مصدر التحليل: Django',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.primaryDark,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            tooltip: 'إعادة جلب التحليل',
            onPressed: _retryAnalysis,
            icon: const Icon(Icons.refresh_rounded),
          ),
          const SizedBox(width: 4),
          OutlinedButton.icon(
            onPressed: () => Navigator.of(context).maybePop(),
            icon: const Icon(Icons.file_upload_outlined, size: 17),
            label: const Text('ملف آخر'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppTheme.primaryDark,
              side: const BorderSide(color: AppTheme.border),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              textStyle: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnalysisBody(AsyncSnapshot<BackendAnalysisResult> snapshot) {
    if (snapshot.hasError) {
      return _statusView(
        icon: Icons.cloud_off_outlined,
        title: 'تعذر إكمال التحليل',
        message: _readableError(snapshot.error!),
        onRetry: _retryAnalysis,
      );
    }

    final result = snapshot.data;
    if (result == null) {
      return _statusView(
        icon: Icons.query_stats_outlined,
        title: 'لا توجد نتيجة تحليل',
        message: 'لم يرجع الخادم نتيجة قابلة للعرض.',
        onRetry: _retryAnalysis,
      );
    }

    return _buildDashboard(result);
  }

  Widget _buildSidebar(BackendAnalysisResult? result) {
    final targets = _navigationItems(result);
    return DashboardSidebar(
      fileName: widget.file.name,
      activeItemId: _activeNavigation,
      items: [for (final target in targets) target.item],
      onItemSelected: (id) {
        setState(() => _activeNavigation = id);
        if (_scaffoldKey.currentState?.isDrawerOpen ?? false) {
          _scaffoldKey.currentState?.closeDrawer();
        }
        for (final target in targets) {
          if (target.item.id == id) {
            _scrollToAnchor(target.targetKey);
            break;
          }
        }
      },
    );
  }

  List<_DashboardNavTarget> _navigationItems(BackendAnalysisResult? result) {
    final items = <_DashboardNavTarget>[
      _DashboardNavTarget(
        item: const DashboardSidebarItem(
          id: 'overview',
          title: 'لوحة التحليل',
          icon: Icons.analytics_outlined,
        ),
        targetKey: _overviewAnchor,
      ),
    ];
    if (result == null) return items;

    final charts = _asList(
      result.dashboard['charts'],
    ).whereType<Map>().map((item) => Map<String, dynamic>.from(item)).toList();
    final sections = _asList(
      result.dashboard['sections'],
    ).whereType<Map>().map((item) => Map<String, dynamic>.from(item)).toList();

    if (charts.isNotEmpty) {
      items.add(
        _DashboardNavTarget(
          item: DashboardSidebarItem(
            id: 'charts',
            title: 'الرسوم التحليلية',
            icon: Icons.stacked_bar_chart_outlined,
            badge: '${charts.length}',
          ),
          targetKey: _chartsAnchor,
        ),
      );
    }

    Map<String, dynamic>? findChart(
      bool Function(String id, String title) matches,
    ) {
      for (final chart in charts) {
        final id = chart['id']?.toString() ?? '';
        final title = chart['title']?.toString() ?? '';
        if (matches(id, title)) return chart;
      }
      return null;
    }

    void addChartItem({
      required String id,
      required String title,
      required IconData icon,
      required Map<String, dynamic>? chart,
    }) {
      if (chart == null) return;
      final chartId =
          chart['id']?.toString() ?? chart['title']?.toString() ?? id;
      items.add(
        _DashboardNavTarget(
          item: DashboardSidebarItem(id: id, title: title, icon: icon),
          targetKey: _chartAnchor(chartId),
        ),
      );
    }

    addChartItem(
      id: 'sales',
      title: 'تحليل المبيعات',
      icon: Icons.query_stats_outlined,
      chart: findChart(
        (id, title) => id == 'sales_trend' || title.contains('اتجاه المبيعات'),
      ),
    );
    addChartItem(
      id: 'products',
      title: 'المنتجات والفئات',
      icon: Icons.category_outlined,
      chart: findChart(
        (id, title) =>
            id == 'top_products' ||
            id == 'category_performance' ||
            title.contains('المنتجات') ||
            title.contains('الفئة'),
      ),
    );
    addChartItem(
      id: 'inventory',
      title: 'تحليل المخزون',
      icon: Icons.inventory_2_outlined,
      chart: findChart(
        (id, title) =>
            id.contains('stock') ||
            id.contains('inventory') ||
            title.contains('المخزون'),
      ),
    );

    Map<String, dynamic>? findSection(
      bool Function(String id, String title) matches,
    ) {
      for (final section in sections) {
        final id = section['id']?.toString() ?? '';
        final title = section['title']?.toString() ?? '';
        if (matches(id, title)) return section;
      }
      return null;
    }

    void addSectionItem({
      required String id,
      required String title,
      required IconData icon,
      required Map<String, dynamic>? section,
    }) {
      if (section == null) return;
      final sectionId =
          section['id']?.toString() ?? section['title']?.toString() ?? id;
      items.add(
        _DashboardNavTarget(
          item: DashboardSidebarItem(id: id, title: title, icon: icon),
          targetKey: _sectionAnchor(sectionId),
        ),
      );
    }

    addSectionItem(
      id: 'alerts',
      title: 'التنبيهات',
      icon: Icons.notifications_active_outlined,
      section: findSection(
        (id, title) => id == 'alerts' || title.contains('التنبيهات'),
      ),
    );
    addSectionItem(
      id: 'recommendations',
      title: 'التوصيات',
      icon: Icons.lightbulb_outline,
      section: findSection(
        (id, title) => id == 'recommendations' || title.contains('التوصيات'),
      ),
    );
    addSectionItem(
      id: 'quality',
      title: 'جودة البيانات',
      icon: Icons.verified_outlined,
      section: findSection(
        (id, title) =>
            id == 'data_quality' ||
            id.contains('quality') ||
            title.contains('جودة البيانات'),
      ),
    );

    return items;
  }

  GlobalKey _chartAnchor(String id) =>
      _chartAnchorKeys.putIfAbsent(id, () => GlobalKey());

  GlobalKey _sectionAnchor(String id) =>
      _sectionAnchorKeys.putIfAbsent(id, () => GlobalKey());

  void _scrollToAnchor(GlobalKey key) {
    final targetContext = key.currentContext;
    if (targetContext == null) return;
    Scrollable.ensureVisible(
      targetContext,
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeInOutCubic,
      alignment: 0.04,
    );
  }

  String _readableError(Object error) {
    final message = error.toString();
    return message.startsWith('Exception: ')
        ? message.substring('Exception: '.length)
        : message;
  }

  Widget _statusView({
    required IconData icon,
    required String title,
    required String message,
    bool showProgress = false,
    VoidCallback? onRetry,
  }) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: AppTheme.surface,
              border: Border.all(color: AppTheme.border),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (showProgress)
                  const SizedBox(
                    width: 42,
                    height: 42,
                    child: CircularProgressIndicator(strokeWidth: 3),
                  )
                else
                  Icon(icon, size: 42, color: AppTheme.primaryDark),
                const SizedBox(height: 18),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    height: 1.6,
                    color: AppTheme.textSecondary,
                  ),
                ),
                if (onRetry != null) ...[
                  const SizedBox(height: 20),
                  FilledButton.icon(
                    onPressed: onRetry,
                    icon: const Icon(Icons.refresh),
                    label: const Text('إعادة المحاولة'),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDashboard(BackendAnalysisResult result) {
    final dashboard = result.dashboard;
    final schemaVersion = dashboard['schema_version'];
    if (schemaVersion != 1) {
      return _statusView(
        icon: Icons.system_update_alt,
        title: 'يلزم تحديث الباك إند',
        message:
            'وصلت نتائج التحليل، لكن الخادم لا يُرجع بعد مخطط الرسوم الديناميكي. انشر تحديث Django الذي يضيف حقل dashboard إلى استجابة التحليل، ثم أعد المحاولة.',
        onRetry: _retryAnalysis,
      );
    }

    final dataset = _asMap(result.analysis['dataset']);
    final metrics = _asList(
      dashboard['metrics'],
    ).whereType<Map>().map((item) => Map<String, dynamic>.from(item)).toList();
    final charts = _asList(
      dashboard['charts'],
    ).whereType<Map>().map((item) => Map<String, dynamic>.from(item)).toList();
    final sections = _asList(
      dashboard['sections'],
    ).whereType<Map>().map((item) => Map<String, dynamic>.from(item)).toList();

    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 1000;
        final contentWidth = math
            .min(1200.0, constraints.maxWidth - (wide ? 72.0 : 32.0))
            .toDouble();
        final crossAxisCount = constraints.maxWidth >= 1100
            ? 4
            : (constraints.maxWidth >= 600 ? 2 : 1);

        return SingleChildScrollView(
          controller: _dashboardScrollController,
          padding: EdgeInsets.symmetric(
            horizontal: wide ? 36 : 16,
            vertical: 24,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1200),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  KeyedSubtree(
                    key: _overviewAnchor,
                    child: _buildRealInsightBanner(
                      fileName: result.fileName,
                      rows: dataset['rows'],
                      columns: dataset['columns_count'],
                      metricCount: metrics.length,
                      chartCount: charts.length,
                    ),
                  ),
                  if (metrics.isNotEmpty) ...[
                    const SizedBox(height: 24),
                    KeyedSubtree(
                      key: _metricsAnchor,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _sectionHeading(
                            'المؤشرات المتاحة من الملف',
                            Icons.insights_outlined,
                          ),
                          const SizedBox(height: 12),
                          GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: metrics.length,
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount:
                                      crossAxisCount < metrics.length
                                      ? crossAxisCount
                                      : metrics.length,
                                  mainAxisSpacing: 12,
                                  crossAxisSpacing: 12,
                                  childAspectRatio: constraints.maxWidth < 600
                                      ? 1.8
                                      : 1.65,
                                ),
                            itemBuilder: (context, index) =>
                                _metricCard(metrics[index]),
                          ),
                        ],
                      ),
                    ),
                  ],
                  if (charts.isNotEmpty) ...[
                    const SizedBox(height: 24),
                    KeyedSubtree(
                      key: _chartsAnchor,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _sectionHeading(
                            'الرسوم التي اختارها محرك التحليل',
                            Icons.bar_chart_rounded,
                          ),
                          const SizedBox(height: 12),
                          _chartsLayout(charts, contentWidth),
                        ],
                      ),
                    ),
                  ] else ...[
                    const SizedBox(height: 20),
                    _emptyChartsNotice(
                      (dashboard['empty_message']?.toString().isNotEmpty ??
                              false)
                          ? dashboard['empty_message'].toString()
                          : 'لا توجد أعمدة أو قيم كافية لإنشاء رسم بياني لهذا الملف.',
                    ),
                  ],
                  for (final section in sections) ...[
                    const SizedBox(height: 20),
                    KeyedSubtree(
                      key: _sectionAnchor(
                        section['id']?.toString() ??
                            section['title']?.toString() ??
                            'section',
                      ),
                      child: _buildSection(section),
                    ),
                  ],
                  if (metrics.isEmpty &&
                      charts.isEmpty &&
                      sections.isEmpty) ...[
                    const SizedBox(height: 20),
                    _emptyChartsNotice(
                      'اكتمل طلب التحليل، لكن الخادم لم يرسل عناصر مناسبة للعرض. تحقق من بيانات الملف ونتيجة المحلل.',
                    ),
                  ],
                  const SizedBox(height: 20),
                  Text(
                    'معرّف التحليل: ${result.fileId}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  /// Keeps the original dashboard's prominent insight banner, but every
  /// displayed value comes from the server response rather than mock values.
  Widget _buildRealInsightBanner({
    required String fileName,
    required Object? rows,
    required Object? columns,
    required int metricCount,
    required int chartCount,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF0FDF4),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.accent.withValues(alpha: 0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.auto_awesome,
              color: AppTheme.primaryDark,
              size: 22,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'ملخص التحليل الفعلي',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryDark,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'تم تحليل "$fileName" من الخادم. يحتوي الملف على '
                  '${_formatNumber(rows)} صفًا و${_formatNumber(columns)} عمودًا، '
                  'واختار محرك التحليل $metricCount مؤشرًا و$chartCount رسمًا '
                  'بناءً على البيانات المتاحة.',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppTheme.textPrimary,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoChip(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppTheme.background,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppTheme.border),
      ),
      child: Text(
        '$label: $value',
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: AppTheme.textPrimary,
        ),
      ),
    );
  }

  Widget _sectionHeading(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: AppTheme.primaryDark, size: 20),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppTheme.textPrimary,
            ),
          ),
        ),
      ],
    );
  }

  Widget _metricCard(Map<String, dynamic> metric) {
    final source = metric['source'];
    final unit = metric['unit']?.toString() ?? '';
    final value = _formatNumber(metric['value']);
    final suffix = unit == 'amount'
        ? 'قيمة مالية'
        : (unit == 'quantity' ? 'كمية' : unit);
    final note = metric['note']?.toString() ?? '';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.border),
        boxShadow: [
          BoxShadow(
            color: AppTheme.darkNavy.withValues(alpha: 0.025),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  metric['title']?.toString() ?? 'مؤشر',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              const Icon(
                Icons.analytics_outlined,
                size: 18,
                color: AppTheme.primaryDark,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value == 'غير متاح'
                ? value
                : '$value${unit == 'amount' ? ' ر.س' : ''}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: AppTheme.textPrimary,
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
            decoration: BoxDecoration(
              color: AppTheme.successBg,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              note.isNotEmpty
                  ? note
                  : (suffix.isNotEmpty ? suffix : _sourceLabel(source)),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: AppTheme.success,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _chartsLayout(List<Map<String, dynamic>> charts, double width) {
    if (width < 760 || charts.length == 1) {
      return Column(
        children: [
          for (var index = 0; index < charts.length; index++) ...[
            _buildAnchoredChartCard(charts[index]),
            if (index < charts.length - 1) const SizedBox(height: 16),
          ],
        ],
      );
    }

    // Retain the original dashboard rhythm: a wider primary chart beside a
    // secondary chart, then a responsive two-column grid for additional charts.
    final remaining = charts.length > 2
        ? charts.sublist(2)
        : <Map<String, dynamic>>[];
    final children = <Widget>[
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(flex: 3, child: _buildAnchoredChartCard(charts[0])),
          const SizedBox(width: 24),
          Expanded(flex: 2, child: _buildAnchoredChartCard(charts[1])),
        ],
      ),
    ];

    if (remaining.isNotEmpty) {
      children.add(const SizedBox(height: 16));
      children.add(
        Wrap(
          spacing: 16,
          runSpacing: 16,
          children: remaining
              .map(
                (chart) => SizedBox(
                  width: (width - 16) / 2,
                  child: _buildAnchoredChartCard(chart),
                ),
              )
              .toList(),
        ),
      );
    }

    return Column(children: children);
  }

  Widget _buildAnchoredChartCard(Map<String, dynamic> chart) {
    final id = chart['id']?.toString() ?? chart['title']?.toString() ?? 'chart';
    return KeyedSubtree(key: _chartAnchor(id), child: _buildChartCard(chart));
  }

  Widget _buildChartCard(Map<String, dynamic> chart) {
    final labels = _asList(
      chart['labels'],
    ).map((value) => value.toString()).toList();
    final values = _asList(chart['values']).map(_asNumber).toList();
    final chartType = chart['chart_type']?.toString() ?? '';
    final pairs = <_ChartPair>[];
    for (
      var index = 0;
      index < labels.length && index < values.length;
      index++
    ) {
      final value = values[index];
      if (value != null) {
        pairs.add(_ChartPair(label: labels[index], value: value));
      }
    }

    Widget chartBody;
    if (pairs.length < 2) {
      chartBody = const _ChartMessage(
        message: 'لا تتوفر قيم رقمية كافية لعرض هذا الرسم.',
      );
    } else if (chartType == 'line') {
      chartBody = _lineChart(pairs);
    } else if (chartType == 'bar') {
      chartBody = _barChart(pairs);
    } else if (chartType == 'pie') {
      chartBody = _pieChart(pairs, chart['unit']?.toString() ?? '');
    } else {
      chartBody = const _ChartMessage(
        message:
            'نوع الرسم المحدد من الخادم غير مدعوم في نسخة الواجهة الحالية.',
      );
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            height: 4,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppTheme.primaryDark,
                  AppTheme.accent,
                  _chartColors[(_asList(chart['labels']).length) %
                      _chartColors.length],
                ],
              ),
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            chart['title']?.toString() ?? 'رسم تحليلي',
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: AppTheme.textPrimary,
            ),
          ),
          if ((chart['description']?.toString() ?? '').isNotEmpty) ...[
            const SizedBox(height: 5),
            Text(
              chart['description'].toString(),
              style: const TextStyle(
                fontSize: 11,
                height: 1.5,
                color: AppTheme.textSecondary,
              ),
            ),
          ],
          const SizedBox(height: 18),
          SizedBox(height: chartType == 'pie' ? 245 : 275, child: chartBody),
          const SizedBox(height: 8),
          Text(
            chart['value_label']?.toString() ?? '',
            style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _lineChart(List<_ChartPair> pairs) {
    final values = pairs.map((pair) => pair.value).toList();
    final minimum = math
        .min(0.0, values.reduce((a, b) => math.min(a, b).toDouble()))
        .toDouble();
    final maximumValue = values.reduce((a, b) => math.max(a, b).toDouble());
    final maximum =
        (maximumValue <= minimum
                ? minimum + 1
                : maximumValue + (maximumValue - minimum) * 0.12)
            .toDouble();
    final labelInterval = math.max(1, (pairs.length / 5).ceil());

    return LineChart(
      LineChartData(
        minY: minimum,
        maxY: maximum,
        minX: 0,
        maxX: (pairs.length - 1).toDouble(),
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          getDrawingHorizontalLine: (_) =>
              const FlLine(color: AppTheme.border, strokeWidth: 1),
        ),
        borderData: FlBorderData(show: false),
        lineTouchData: const LineTouchData(enabled: true),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 48,
              getTitlesWidget: (value, meta) => Padding(
                padding: const EdgeInsetsDirectional.only(end: 5),
                child: Text(
                  _compactNumber(value),
                  style: const TextStyle(
                    fontSize: 9,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ),
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              interval: labelInterval.toDouble(),
              reservedSize: 36,
              getTitlesWidget: (value, meta) {
                final index = value.round();
                if (index < 0 || index >= pairs.length) {
                  return const SizedBox.shrink();
                }
                return SideTitleWidget(
                  meta: meta,
                  space: 8,
                  child: SizedBox(
                    width: 48,
                    child: Text(
                      _shortLabel(pairs[index].label, 10),
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 9,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        lineBarsData: [
          LineChartBarData(
            spots: [
              for (var index = 0; index < pairs.length; index++)
                FlSpot(index.toDouble(), pairs[index].value),
            ],
            isCurved: true,
            color: AppTheme.primaryDark,
            barWidth: 3,
            isStrokeCapRound: true,
            dotData: const FlDotData(show: true),
            belowBarData: BarAreaData(
              show: true,
              color: AppTheme.accent.withValues(alpha: 0.12),
            ),
          ),
        ],
      ),
      duration: const Duration(milliseconds: 250),
    );
  }

  Widget _barChart(List<_ChartPair> pairs) {
    final values = pairs.map((pair) => pair.value).toList();
    final maximumValue = values.reduce((a, b) => math.max(a, b).toDouble());
    final minimumValue = values.reduce((a, b) => math.min(a, b).toDouble());
    final minimum = math.min(0.0, minimumValue).toDouble();
    final maximum =
        (maximumValue <= minimum
                ? minimum + 1
                : maximumValue + (maximumValue - minimum) * 0.12)
            .toDouble();
    final labelInterval = math.max(1, (pairs.length / 6).ceil());

    return BarChart(
      BarChartData(
        minY: minimum,
        maxY: maximum,
        barGroups: [
          for (var index = 0; index < pairs.length; index++)
            BarChartGroupData(
              x: index,
              barRods: [
                BarChartRodData(
                  toY: pairs[index].value,
                  color: _chartColors[index % _chartColors.length],
                  width: math.min(28.0, 250.0 / pairs.length).toDouble(),
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(4),
                  ),
                ),
              ],
            ),
        ],
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          getDrawingHorizontalLine: (_) =>
              const FlLine(color: AppTheme.border, strokeWidth: 1),
        ),
        borderData: FlBorderData(show: false),
        barTouchData: BarTouchData(enabled: true),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 48,
              getTitlesWidget: (value, meta) => Padding(
                padding: const EdgeInsetsDirectional.only(end: 5),
                child: Text(
                  _compactNumber(value),
                  style: const TextStyle(
                    fontSize: 9,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ),
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              interval: labelInterval.toDouble(),
              reservedSize: 43,
              getTitlesWidget: (value, meta) {
                final index = value.round();
                if (index < 0 || index >= pairs.length) {
                  return const SizedBox.shrink();
                }
                return SideTitleWidget(
                  meta: meta,
                  space: 8,
                  child: SizedBox(
                    width: 58,
                    child: Text(
                      _shortLabel(pairs[index].label, 9),
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 9,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
      duration: const Duration(milliseconds: 250),
    );
  }

  Widget _pieChart(List<_ChartPair> pairs, String unit) {
    final validPairs = pairs.where((pair) => pair.value >= 0).toList();
    final total = validPairs.fold<double>(0, (sum, pair) => sum + pair.value);
    if (validPairs.length < 2 || total <= 0) {
      return const _ChartMessage(
        message: 'لا توجد قيم موجبة كافية لإنشاء مخطط دائري.',
      );
    }

    return Row(
      children: [
        Expanded(
          flex: 5,
          child: PieChart(
            PieChartData(
              centerSpaceRadius: 30,
              sectionsSpace: 2,
              sections: [
                for (var index = 0; index < validPairs.length; index++)
                  PieChartSectionData(
                    value: validPairs[index].value,
                    color: _chartColors[index % _chartColors.length],
                    radius: 64,
                    title:
                        '${(validPairs[index].value / total * 100).round()}%',
                    titleStyle: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
              ],
            ),
            duration: const Duration(milliseconds: 250),
          ),
        ),
        Expanded(
          flex: 4,
          child: ListView.separated(
            physics: const NeverScrollableScrollPhysics(),
            shrinkWrap: true,
            itemCount: validPairs.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final pair = validPairs[index];
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    margin: const EdgeInsets.only(top: 4),
                    width: 9,
                    height: 9,
                    decoration: BoxDecoration(
                      color: _chartColors[index % _chartColors.length],
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 7),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          pair.label,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 10,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        Text(
                          '${_formatNumber(pair.value)}${unit == 'count' ? ' منتج' : ''}',
                          style: const TextStyle(
                            fontSize: 10,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildSection(Map<String, dynamic> section) {
    final type = section['type']?.toString() ?? '';
    final title = section['title']?.toString() ?? 'تفاصيل التحليل';
    final color = type == 'list' && section['id'] == 'alerts'
        ? AppTheme.warning
        : AppTheme.primaryDark;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                type == 'quality_summary'
                    ? Icons.fact_check_outlined
                    : (section['id'] == 'alerts'
                          ? Icons.warning_amber_rounded
                          : Icons.lightbulb_outline),
                color: color,
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (type == 'quality_summary')
            _qualitySummary(section)
          else if (type == 'list')
            _itemsSection(_asList(section['items']))
          else
            const _ChartMessage(
              message:
                  'نوع القسم المحدد من الخادم غير مدعوم في الواجهة الحالية.',
            ),
        ],
      ),
    );
  }

  Widget _qualitySummary(Map<String, dynamic> section) {
    final missing = _asNumber(section['missing_percentage']);
    final issues = section['issue_types_count'];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            _infoChip(
              'القيم المفقودة',
              missing == null ? 'غير متاح' : '${missing.toStringAsFixed(2)}%',
            ),
            _infoChip(
              'الخلايا المفقودة',
              _formatNumber(section['missing_cells']),
            ),
            _infoChip(
              'صفوف بها نقص',
              _formatNumber(section['rows_with_missing_values']),
            ),
            _infoChip('أنواع الملاحظات', _formatNumber(issues)),
          ],
        ),
        if ((section['message']?.toString() ?? '').isNotEmpty) ...[
          const SizedBox(height: 12),
          Text(
            section['message'].toString(),
            style: const TextStyle(
              fontSize: 12,
              height: 1.6,
              color: AppTheme.textSecondary,
            ),
          ),
        ],
      ],
    );
  }

  Widget _itemsSection(List<dynamic> items) {
    if (items.isEmpty) {
      return const _ChartMessage(message: 'لا توجد عناصر متاحة للعرض.');
    }
    return Column(
      children: [
        for (var index = 0; index < items.length; index++) ...[
          if (index > 0) const Divider(height: 18, color: AppTheme.border),
          Builder(
            builder: (context) {
              final item = _asMap(items[index]);
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item['title']?.toString() ?? 'ملاحظة',
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  if ((item['message']?.toString() ?? '').isNotEmpty) ...[
                    const SizedBox(height: 5),
                    Text(
                      item['message'].toString(),
                      style: const TextStyle(
                        fontSize: 12,
                        height: 1.6,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ],
              );
            },
          ),
        ],
      ],
    );
  }

  Widget _emptyChartsNotice(String message) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline, color: AppTheme.textSecondary),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                height: 1.6,
                fontSize: 12,
                color: AppTheme.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _shortLabel(String value, int maxCharacters) {
    if (value.length <= maxCharacters) return value;
    return '${value.substring(0, maxCharacters - 1)}…';
  }

  String _compactNumber(double value) {
    final magnitude = value.abs();
    if (magnitude >= 1000000000) {
      return '${(value / 1000000000).toStringAsFixed(1)}B';
    }
    if (magnitude >= 1000000) return '${(value / 1000000).toStringAsFixed(1)}M';
    if (magnitude >= 1000) return '${(value / 1000).toStringAsFixed(1)}K';
    return value.toStringAsFixed(value % 1 == 0 ? 0 : 1);
  }
}

class _ChartPair {
  final String label;
  final double value;

  const _ChartPair({required this.label, required this.value});
}

class _ChartMessage extends StatelessWidget {
  final String message;

  const _ChartMessage({required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 12,
            height: 1.5,
            color: AppTheme.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _DashboardNavTarget {
  final DashboardSidebarItem item;
  final GlobalKey targetKey;

  const _DashboardNavTarget({required this.item, required this.targetKey});
}
