import 'package:flutter/material.dart';
import '../../../core/models/analysis_result_model.dart';
import '../../../core/models/backend_analysis_result.dart';
import '../../analysis/models/dashboard_chart_data.dart';
import '../../analysis/widgets/stockmind_logo_icon.dart';
import 'charts/backend_chart_spec.dart';
import 'dashboard_chart_painters.dart';
import 'charts/charts.dart';
import '../../alerts_recommendations/widgets/alerts_recommendations_content.dart';
import '../../smart_analyst/widgets/smart_analyst_content.dart';

/// Desktop Dashboard 1: لوحة نتائج التحليل (Desktop Overview / Analysis Dashboard)
/// Matches Image 3 precisely.
class DesktopAnalysisDashboard extends StatefulWidget {
  final AnalysisResultModel? result;
  final DashboardChartData? chartData;
  final BackendDashboardData? backendDashboard;
  final BackendAnalysisResult? backendAnalysis;
  final String? backendFileName;
  final String activeNavId;
  final ValueChanged<String>? onNavChanged;
  final VoidCallback? onUploadNewFile;
  final VoidCallback? onExportPdf;
  final VoidCallback? onReturnToUpload;
  final VoidCallback? onViewProductAnalysis;
  final VoidCallback? onViewInventoryDetails;
  final VoidCallback? onViewAlertsDetails;
  final VoidCallback? onViewAiRecommendations;
  final VoidCallback? onViewDataQualityReport;

  const DesktopAnalysisDashboard({
    super.key,
    this.result,
    this.chartData,
    this.backendDashboard,
    this.backendAnalysis,
    this.backendFileName,
    this.activeNavId = 'analytics-dashboard',
    this.onNavChanged,
    this.onUploadNewFile,
    this.onExportPdf,
    this.onReturnToUpload,
    this.onViewProductAnalysis,
    this.onViewInventoryDetails,
    this.onViewAlertsDetails,
    this.onViewAiRecommendations,
    this.onViewDataQualityReport,
  });

  @override
  State<DesktopAnalysisDashboard> createState() =>
      _DesktopAnalysisDashboardState();
}

class _DesktopAnalysisDashboardState extends State<DesktopAnalysisDashboard> {
  bool _showAllTopProducts = false;
  bool _showAllAlerts = false;
  bool _showAllRecommendations = false;

  Map<String, dynamic>? _backendSection(String id) => widget.backendDashboard?.section(id);

  List<Map<String, dynamic>> _backendItems(String id) => widget.backendDashboard?.sectionItems(id) ?? const <Map<String, dynamic>>[];

  num? _backendNumber(Object? value) => value is num ? value : null;

  String _formatBackendNumber(num value, {int decimals = 0}) {
    final raw = decimals == 0 && value == value.roundToDouble()
        ? value.toInt().toString()
        : value.toStringAsFixed(decimals);
    return raw.replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (match) => ',');
  }

  BackendChartSpec? get _backendTrend => widget.backendDashboard?.chart('sales_trend');
  List<double> get _backendTrendValues => _backendTrend?.values ?? const <double>[];
  List<String> get _backendTrendLabels => _backendTrend?.labels ?? const <String>[];

  String _backendTrendChangeText() {
    final values = _backendTrendValues;
    if (values.length < 2 || values.first == 0) return 'لا تتوفر مقارنة زمنية';
    final change = (values.last - values.first) / values.first.abs() * 100;
    final sign = change > 0 ? '+' : '';
    return 'التغير بين أول وآخر فترة: $sign${change.toStringAsFixed(1)}%';
  }

  String _backendTrendDescription() {
    final chart = _backendTrend;
    if (chart == null) return 'لا تتوفر تواريخ ومبيعات رقمية كافية لعرض الاتجاه الزمني';
    return '${chart.description} (${chart.labels.length} فترة)';
  }

  String _backendPeriodLabel() {
    final dashboard = widget.backendDashboard;
    if (dashboard == null) return '01 يناير - 30 يونيو 2024';
    for (final chart in dashboard.charts) {
      if (chart.id == 'sales_trend' && chart.labels.isNotEmpty) {
        return chart.labels.length == 1 ? chart.labels.first : '${chart.labels.first} - ${chart.labels.last}';
      }
    }
    return 'الفترة غير متاحة';
  }

  String _backendRowsLabel() {
    final dashboard = widget.backendDashboard;
    if (dashboard == null) return 'عدد الحركات المحللة: 154,200 معاملة موثقة';
    final rows = dashboard.dataset['rows'];
    return rows is num ? 'عدد الصفوف المحللة: ${rows.toInt()}' : 'عدد الصفوف غير متاح';
  }

  String _backendMetricValue(String key, String previewValue) {
    final dashboard = widget.backendDashboard;
    if (dashboard == null) return previewValue;
    final metric = dashboard.metric(key);
    final value = metric?['value'];
    if (value is! num) return 'غير متاح';
    final raw = value.toDouble();
    final rounded = raw == raw.roundToDouble() ? raw.toInt().toString() : raw.toStringAsFixed(2);
    final formatted = rounded.replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (m) => ',');
    return metric?['unit']?.toString() == 'percentage' ? '$formatted%' : formatted;
  }

  String _backendMetricUnit(String key, String previewUnit) {
    final dashboard = widget.backendDashboard;
    if (dashboard == null) return previewUnit;
    final metric = dashboard.metric(key);
    if (metric == null) return '';
    final unit = metric['unit']?.toString() ?? '';
    if (unit == 'quantity') return 'كمية';
    if (unit == 'count') return 'عدد';
    if (unit == 'amount') return 'مبلغ';
    return unit;
  }


  late DashboardChartData _data;
  late String _currentNavId;
  final GlobalKey _chartsSectionKey = GlobalKey();
  String _trendPeriod = 'monthly'; // 'weekly', 'monthly', 'quarterly'
  final ScrollController _scrollController = ScrollController();
  int? _trendHoverIdx;

  void _updateTrendHover(Offset localPos, double width) {
    if (width <= 0) return;
    final count = widget.backendDashboard == null ? 6 : _backendTrendValues.length;
    if (count < 2) return;
    final slotW = width / (count - 1);
    final idx = (localPos.dx / slotW).round().clamp(0, count - 1);
    if (_trendHoverIdx != idx) setState(() => _trendHoverIdx = idx);
  }

  String? _getTrendTooltip(int idx) {
    if (widget.backendDashboard != null) {
      final values = _backendTrendValues;
      final labels = _backendTrendLabels;
      if (idx < 0 || idx >= values.length || idx >= labels.length) return null;
      final unit = _backendTrend?.unit == 'amount' ? '' : ' ${_backendTrend?.unit ?? ''}';
      return '${labels[idx]}: ${_formatBackendNumber(values[idx], decimals: values[idx] == values[idx].roundToDouble() ? 0 : 2)}$unit';
    }
    const labels = ['يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو'];
    final vals = _trendPeriod == 'monthly'
        ? ['240,000', '280,000', '295,000', '310,000', '345,000', '372,500']
        : _trendPeriod == 'quarterly'
            ? ['720,000', '780,000', '820,000', '890,000', '950,000', '1,050,000']
            : ['55,000', '62,000', '68,000', '74,000', '81,000', '92,000'];
    if (idx < 0 || idx >= labels.length) return null;
    return '${labels[idx]}: ${vals[idx]} ر.س';
  }

  void _triggerScrollForNav(String id) {
    if (id == 'charts-gallery') {
      // In Web, the charts gallery is on the SAME page as the analysis dashboard!
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_chartsSectionKey.currentContext != null) {
          Scrollable.ensureVisible(
            _chartsSectionKey.currentContext!,
            duration: const Duration(milliseconds: 600),
            curve: Curves.easeInOutCubic,
          );
        }
      });
    } else if (id == 'analytics-dashboard') {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scrollController.hasClients) {
          _scrollController.animateTo(
            0,
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeOutCubic,
          );
        }
      });
    }
  }

  void _handleNavSelection(String id) {
    if (_currentNavId != id) {
      setState(() => _currentNavId = id);
      widget.onNavChanged?.call(id);
      _triggerScrollForNav(id);
    }
  }

  @override
  void initState() {
    super.initState();
    _currentNavId = widget.activeNavId;
    _data = widget.chartData ?? DashboardChartData.fromResult(widget.result);
  }

  @override
  void didUpdateWidget(covariant DesktopAnalysisDashboard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.chartData != null) {
      _data = widget.chartData!;
    } else if (oldWidget.result != widget.result) {
      _data = DashboardChartData.fromResult(widget.result);
    }
    if (oldWidget.activeNavId != widget.activeNavId) {
      _currentNavId = widget.activeNavId;
      _triggerScrollForNav(widget.activeNavId);
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        body: Row(
          children: [
            // 1. Fixed Right Sidebar (280px)
            _buildSidebar(),

            // 2. Main Content Area
            Expanded(
              child: Column(
                children: [
                  // Top Navbar Header
                  _buildTopNavbar(),

                  // Scrollable Dashboard Body or Empty State
                  Expanded(
                    child: _currentNavId == 'sales-analysis'
                        ? _buildEmptyDesktopSection(
                            title: 'تحليل المبيعات',
                            subtitle:
                                'لوحة تفصيلية متقدمة لمسارات وقنوات وأداء المبيعات',
                            icon: Icons.point_of_sale_rounded,
                          )
                        : _currentNavId == 'alerts-recommendations'
                            ? AlertsRecommendationsContent(
                                fileName: widget.backendFileName ?? 'ملف التحليل',
                                analysis: widget.backendAnalysis?.analysis,
                              )
                            : (_currentNavId == 'ai-market-analyst' ||
                                    _currentNavId == 'smart-analyst')
                                ? SmartAnalystContent(
                                    fileName: widget.backendFileName ??
                                        'ملف التحليل',
                                    fileId: widget.backendAnalysis?.fileId,
                                    analysisResult: widget.backendAnalysis,
                                    onBackToDashboard: () =>
                                        _handleNavSelection(
                                            'analytics-dashboard'),
                                  )
                                : _buildMainDashboardBody(),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMainDashboardBody() {
    return SingleChildScrollView(
      controller: _scrollController,
      padding: const EdgeInsets.symmetric(
        horizontal: 32,
        vertical: 24,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Executive Header Section
          _buildExecutiveHeader(),
          const SizedBox(height: 20),

          // Top Row: 4 KPI Cards
          _buildKpiCardsRow(),
          const SizedBox(height: 20),

          // Analytical Core (Left: Top Products, Right: Sales Trend)
          // Keep the original layout; only the data source changes after backend analysis.
          _buildAnalyticalCoreRow(),
          const SizedBox(height: 20),

          // Data-driven dashboard charts selected by Django for this file
          // "معرض الرسوم البيانية في الويب هذا يكون في نفس صفحة لوحة التحليل"
          Container(
            key: _chartsSectionKey,
            child: DashboardChartsSection(
              data: _data,
              isDesktop: true,
              backendDashboard: widget.backendDashboard,
            ),
          ),
          const SizedBox(height: 20),

          _buildOperationalRow(),
          const SizedBox(height: 20),
          _buildDataQualityCard(),
          const SizedBox(height: 24),

          // Bottom Action Buttons
          _buildBottomActionButtons(),
          const SizedBox(height: 32),

          // Desktop Footer
          _buildFooter(),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildEmptyDesktopSection({
    required String title,
    required String subtitle,
    required IconData icon,
  }) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Section Top Banner
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE2E8F0)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.02),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFF6FF),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFDBEAFE)),
                  ),
                  child: Icon(icon, color: const Color(0xFF2563EB), size: 28),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            title,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFF0F172A),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF1F5F9),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: const Color(0xFFCBD5E1)),
                            ),
                            child: const Text(
                              'قيد التجهيز',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF475569),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          fontSize: 13,
                          color: Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),

          // Big Empty Card
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 72),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE2E8F0)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.02),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 88,
                      height: 88,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        shape: BoxShape.circle,
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Icon(icon, size: 42, color: const Color(0xFF94A3B8)),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'قسم $title فارغ حالياً',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'هذا القسم فارغ حالياً، وسيتم تفعيله والعمل عليه لاحقاً.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        color: Color(0xFF64748B),
                        height: 1.6,
                      ),
                    ),
                    const SizedBox(height: 28),
                    ElevatedButton.icon(
                      onPressed: () => _handleNavSelection('analytics-dashboard'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF005B41),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 14,
                        ),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                      label: const Text(
                        'العودة إلى لوحة التحليل',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // SIDEBAR
  // ==========================================
  Widget _buildSidebar() {
    final navItems = [
      {
        'id': 'analytics-dashboard',
        'title': 'لوحة التحليل',
        'icon': Icons.insights_rounded,
        'isEnabled': true,
      },
      {
        'id': 'charts-gallery',
        'title': 'معرض الرسوم البيانية',
        'icon': Icons.auto_awesome_mosaic_rounded,
        'isEnabled': true,
      },
      {
        'id': 'sales-analysis',
        'title': 'تحليل المبيعات',
        'icon': Icons.point_of_sale_rounded,
        'isEnabled': false,
      },
      {
        'id': 'products-categories',
        'title': 'المنتجات والفئات',
        'icon': Icons.category_rounded,
        'isEnabled': false,
      },
      {
        'id': 'inventory-analysis',
        'title': 'تحليل المخزون',
        'icon': Icons.storefront_rounded,
        'isEnabled': false,
      },
      {
        'id': 'ai-market-analyst',
        'title': 'المحلل الذكي',
        'icon': Icons.psychology_rounded,
        'isEnabled': true,
      },
      {
        'id': 'alerts-recommendations',
        'title': 'التنبيهات والتوصيات',
        'icon': Icons.notifications_active_outlined,
        'isEnabled': true,
      },
      {
        'id': 'data-quality',
        'title': 'جودة البيانات',
        'icon': Icons.verified_user_outlined,
        'isEnabled': false,
      },
      {
        'id': 'analysis-history',
        'title': 'سجل التحليلات',
        'icon': Icons.history_rounded,
        'isEnabled': false,
      },
    ];

    return Container(
      width: 280,
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          left: BorderSide(color: Color(0xFFE2E8F0), width: 1),
        ),
      ),
      child: Column(
        children: [
          // Logo & Brand Header
          Container(
            height: 72,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: Color(0xFFEFF4FF), width: 1),
              ),
            ),
            child: const Row(
              children: [
                StockMindLogoIcon(size: 38, borderRadius: 10),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'StockMind AI',
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF005B41),
                          height: 1.1,
                        ),
                      ),
                      SizedBox(height: 3),
                      Text(
                        'منصة التحليلات الذكية',
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 10,
                          color: Color(0xFF64748B),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Navigation Links
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
              children: [
                for (final item in navItems) ...[
                  _buildSidebarItem(
                    id: item['id'] as String,
                    title: item['title'] as String,
                    icon: item['icon'] as IconData,
                    isActive: _currentNavId == item['id'],
                    isEnabled: item['isEnabled'] as bool,
                  ),
                ],
              ],
            ),
          ),

          // Bottom Settings link
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: const BoxDecoration(
              border: Border(
                top: BorderSide(color: Color(0xFFEFF4FF), width: 1),
              ),
            ),
            child: InkWell(
              onTap: () {},
              borderRadius: BorderRadius.circular(8),
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                child: Row(
                  children: [
                    Icon(Icons.settings_outlined,
                        size: 18, color: Color(0xFF64748B)),
                    SizedBox(width: 10),
                    Text(
                      'الإعدادات',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF475569),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSidebarItem({
    required String id,
    required String title,
    required IconData icon,
    required bool isActive,
    bool isEnabled = true,
  }) {
    if (!isEnabled) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            children: [
              Icon(
                icon,
                size: 20,
                color: const Color(0xFFCBD5E1),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF94A3B8),
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: const Text(
                  'قريباً',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF94A3B8),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _handleNavSelection(id),
          borderRadius: BorderRadius.circular(10),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            decoration: BoxDecoration(
              color: isActive ? const Color(0xFF005B41) : Colors.transparent,
              borderRadius: BorderRadius.circular(10),
              boxShadow: isActive
                  ? [
                      BoxShadow(
                        color: const Color(0xFF005B41).withValues(alpha: 0.2),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ]
                  : null,
            ),
            child: Row(
              children: [
                Icon(
                  icon,
                  size: 20,
                  color: isActive ? Colors.white : const Color(0xFF475569),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: isActive ? FontWeight.w800 : FontWeight.w600,
                      color: isActive ? Colors.white : const Color(0xFF1E293B),
                    ),
                  ),
                ),
                if (id == 'charts-gallery')
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                    decoration: BoxDecoration(
                      color: isActive
                          ? Colors.white.withValues(alpha: 0.2)
                          : const Color(0xFFECFDF5),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      '${widget.backendDashboard?.charts.length ?? 18} رسم',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color:
                            isActive ? Colors.white : const Color(0xFF005B41),
                      ),
                    ),
                  ),
                if (id == 'ai-market-analyst')
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                    decoration: BoxDecoration(
                      color: isActive
                          ? Colors.white.withValues(alpha: 0.2)
                          : const Color(0xFFE5EEFF),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      'AI PRO',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color:
                            isActive ? Colors.white : const Color(0xFF005C55),
                      ),
                    ),
                  ),
                if (id == 'alerts-recommendations')
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                    decoration: BoxDecoration(
                      color: const Color(0xFFBA1A1A),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Text(
                      '3',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ==========================================
  // TOP NAVBAR
  // ==========================================
  Widget _buildTopNavbar() {
    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 32),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(color: Color(0xFFE2E8F0), width: 1),
        ),
      ),
      child: Row(
        children: [
          // User Avatar
          Container(
            width: 36,
            height: 36,
            decoration: const BoxDecoration(
              color: Color(0xFF005B41),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.person_outline_rounded,
              color: Colors.white,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),

          // Language toggle
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: const Row(
              children: [
                Icon(Icons.language_rounded,
                    size: 14, color: Color(0xFF475569)),
                SizedBox(width: 6),
                Text(
                  'العربية',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E293B),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 14),

          // Primary Button: رفع ملف جديد / تحليل جديد
          ElevatedButton.icon(
            onPressed: widget.onUploadNewFile,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF005B41),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            icon: const Icon(Icons.upload_file_rounded, size: 16),
            label: const Text(
              'رفع ملف جديد / تحليل جديد',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
            ),
          ),

          const Spacer(),

          // File badge: sales_data.xlsx • اكتمل التحليل
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFFECFDF5),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFA7F3D0)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.check_circle_outline_rounded,
                  size: 14,
                  color: Color(0xFF059669),
                ),
                const SizedBox(width: 6),
                Text(
                  '${widget.backendFileName ?? _data.fileName} • اكتمل التحليل',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF065F46),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // EXECUTIVE PAGE HEADER
  // ==========================================
  Widget _buildExecutiveHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Title & Badges
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 12,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        const Text(
                          'لوحة نتائج التحليل',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFFECFDF5),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: const Color(0xFFA7F3D0)),
                          ),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.circle,
                                    size: 6, color: Color(0xFF059669)),
                                const SizedBox(width: 5),
                                Text(
                                  '${widget.backendFileName ?? _data.fileName} • اكتمل التحليل بنجاح',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF065F46),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'نظرة شاملة ومعمقة بالذكاء الاصطناعي على أداء المبيعات، مؤشرات المخزون والتوصيات التشغيلية الذكية',
                      style: TextStyle(
                        fontSize: 13,
                        color: Color(0xFF64748B),
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 14,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.calendar_today_outlined,
                                  size: 13, color: Color(0xFF64748B)),
                              SizedBox(width: 6),
                              Text(
                                widget.backendDashboard == null ? 'الفترة المحللة: 01 يناير 2024 - 30 يونيو 2024' : 'الفترة المحللة: ${_backendPeriodLabel()}',
                                style: TextStyle(
                                    fontSize: 11, color: Color(0xFF475569)),
                              ),
                            ],
                          ),
                        ),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.receipt_long_outlined,
                                  size: 13, color: Color(0xFF64748B)),
                              SizedBox(width: 6),
                              Text(
                                _backendRowsLabel(),
                                style: TextStyle(
                                    fontSize: 11, color: Color(0xFF475569)),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Action Buttons Row: + تحليل ملف جديد & تصدير التقرير
              Row(
                children: [
                  OutlinedButton.icon(
                    onPressed: widget.onExportPdf,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF1E293B),
                      side: const BorderSide(color: Color(0xFFCBD5E1)),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    icon: const Icon(Icons.download_rounded, size: 16),
                    label: const Text(
                      'تصدير التقرير التنفيذي',
                      style: TextStyle(
                          fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(width: 10),
                  ElevatedButton.icon(
                    onPressed: widget.onUploadNewFile,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF005B41),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 18, vertical: 12),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: const Text(
                      'تحليل ملف جديد',
                      style: TextStyle(
                          fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ==========================================
  // TOP ROW: 4 LARGE KPI CARDS
  // ==========================================
  Widget _buildKpiCardsRow() {
    return Row(
      children: [
        // KPI 1: إجمالي المبيعات المحققة
        Expanded(
          child: _buildDesktopKpiCard(
            title: 'إجمالي المبيعات المحققة',
            value: _backendMetricValue('total_sales', '1,842,500'),
            unit: _backendMetricUnit('total_sales', 'ر.س'),
            badgeText: widget.backendDashboard == null ? '↑ +14.2%' : null,
            badgeBg: widget.backendDashboard == null ? const Color(0xFFD1FAE5) : null,
            badgeColor: widget.backendDashboard == null ? const Color(0xFF065F46) : null,
            subtitle: widget.backendDashboard == null ? 'مقارنة بالفترة السابقة' : null,
            icon: Icons.storefront_outlined,
            iconBg: const Color(0xFFE0F2FE),
            iconColor: const Color(0xFF0284C7),
          ),
        ),
        const SizedBox(width: 16),

        // KPI 2: الكمية الإجمالية المباعة
        Expanded(
          child: _buildDesktopKpiCard(
            title: 'الكمية الإجمالية المباعة',
            value: _backendMetricValue('total_quantity_sold', '42,650'),
            unit: _backendMetricUnit('total_quantity_sold', 'قطعة'),
            extraTag: widget.backendDashboard == null ? '18 فئة منتجات بالكامل' : null,
            icon: Icons.shopping_bag_outlined,
            iconBg: const Color(0xFFF1F5F9),
            iconColor: const Color(0xFF475569),
          ),
        ),
        const SizedBox(width: 16),

        // KPI 3: مجمل الربح التقديري
        Expanded(
          child: _buildDesktopKpiCard(
            title: 'مجمل الربح التقديري',
            value: _backendMetricValue('profit', '534,325'),
            unit: _backendMetricUnit('profit', 'ر.س'),
            badgeText: widget.backendDashboard == null ? 'تقديري' : null,
            badgeBg: widget.backendDashboard == null ? const Color(0xFFF1F5F9) : null,
            badgeColor: widget.backendDashboard == null ? const Color(0xFF64748B) : null,
            subtitle: widget.backendDashboard == null ? 'فارق الإيرادات والتكلفة المقدرة للبضاعة' : null,
            icon: Icons.payments_outlined,
            iconBg: const Color(0xFFE0F2FE),
            iconColor: const Color(0xFF0284C7),
          ),
        ),
        const SizedBox(width: 16),

        // KPI 4: هامش مجمل الربح
        Expanded(
          child: _buildDesktopKpiCard(
            title: widget.backendDashboard == null ? 'هامش مجمل الربح' : 'هامش الربح',
            value: widget.backendDashboard == null ? '29.0%' : _backendMetricValue('gross_margin_percentage', 'غير متاح'),
            unit: '',
            badgeText: widget.backendDashboard == null ? '↑ +2.1%' : null,
            badgeBg: widget.backendDashboard == null ? const Color(0xFFD1FAE5) : null,
            badgeColor: widget.backendDashboard == null ? const Color(0xFF065F46) : null,
            subtitle: widget.backendDashboard == null ? 'مبني على تكلفة الشراء المرفوعة بالملف' : null,
            icon: Icons.percent_rounded,
            iconBg: const Color(0xFFEDE9FE),
            iconColor: const Color(0xFF7C3AED),
          ),
        ),
      ],
    );
  }

  Widget _buildDesktopKpiCard({
    required String title,
    required String value,
    required String unit,
    String? subtitle,
    String? badgeText,
    Color? badgeBg,
    Color? badgeColor,
    String? extraTag,
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
  }) {
    return _InteractiveDesktopKpiCard(
      title: title,
      value: value,
      unit: unit,
      subtitle: subtitle,
      badgeText: badgeText,
      badgeBg: badgeBg,
      badgeColor: badgeColor,
      extraTag: extraTag,
      icon: icon,
      iconBg: iconBg,
      iconColor: iconColor,
    );
  }

  // ==========================================
  // ANALYTICAL CORE ROW (Top Products + Sales Trend)
  // ==========================================
  Widget _buildAnalyticalCoreRow() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Left Column: Top Performing Products (36% width)
        Expanded(
          flex: 36,
          child: _buildTopProductsColumn(),
        ),
        const SizedBox(width: 20),

        // Right Column: Sales Trend (64% width)
        Expanded(
          flex: 64,
          child: _buildSalesTrendColumn(),
        ),
      ],
    );
  }

  Widget _buildTopProductsColumn() {
    final backendMode = widget.backendDashboard != null;
    final backendProducts = _backendItems('top_products');
    final rankingValues = backendProducts
        .map((item) => _backendNumber(item['ranking_value']) ?? 0)
        .where((value) => value > 0)
        .toList(growable: false);
    final maxRanking = rankingValues.isEmpty
        ? 0.0
        : rankingValues.reduce((a, b) => a > b ? a : b);
    final products = backendMode
        ? backendProducts.asMap().entries.map((entry) {
            final item = entry.value;
            final ranking = _backendNumber(item['ranking_value']) ?? 0;
            final sales = _backendNumber(item['sales_amount']);
            final quantity = _backendNumber(item['quantity_sold']);
            return <String, Object>{
              'rank': entry.key + 1,
              'title': item['title']?.toString() ?? 'منتج غير مسمى',
              'price': sales == null ? 'غير متاح' : _formatBackendNumber(sales, decimals: sales == sales.roundToDouble() ? 0 : 2),
              'quantity': quantity == null ? 'الكمية: غير متاحة' : 'الكمية: ${_formatBackendNumber(quantity)}',
              'share': ranking < 0
                  ? 'صافي قيمة سالبة'
                  : maxRanking <= 0
                      ? 'لا توجد قيمة موجبة'
                      : '${(ranking / maxRanking * 100).toStringAsFixed(1)}% من أعلى قيمة موجبة',
              'progress': ranking <= 0 || maxRanking <= 0
                  ? 0.0
                  : (ranking / maxRanking).clamp(0.0, 1.0).toDouble(),
              'isTop': entry.key == 0,
            };
          }).toList(growable: false)
        : [
      {
        'rank': 1,
        'title': 'سيروم الهيالورونيك المركز 50 مل',
        'price': '312,400 ر.س',
        'quantity': 'الكمية: 4,800 قطعة',
        'share': '85% من مستهدف الفئة',
        'progress': 0.85,
        'isTop': true,
      },
      {
        'rank': 2,
        'title': 'كريم الترطيب الليلي الفائق',
        'price': '245,100 ر.س',
        'quantity': 'الكمية: 3,210 قطعة',
        'share': '68% من المستهدف',
        'progress': 0.68,
        'isTop': false,
      },
      {
        'rank': 3,
        'title': 'غسول البشرة الرغوي 200 مل',
        'price': '189,600 ر.س',
        'quantity': 'الكمية: 5,400 قطعة (الأعلى مبيعاً عدداً)',
        'share': '52% من المستهدف',
        'progress': 0.52,
        'isTop': false,
      },
      {
        'rank': 4,
        'title': 'واقي الشمس المعدني +SPF50',
        'price': '142,800 ر.س',
        'quantity': 'الكمية: 2,950 قطعة',
        'share': '39% من المستهدف',
        'progress': 0.39,
        'isTop': false,
      },
    ];
    final visibleProducts = backendMode && !_showAllTopProducts
        ? products.take(4).toList(growable: false)
        : products;
    final remainingProducts = products.length - visibleProducts.length;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'أفضل المنتجات أداءً',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      backendMode
                          ? (widget.backendDashboard?.section('top_products')?['value_label']?.toString() == 'الكمية المباعة' ? 'المنتجات الأعلى حسب الكمية المباعة' : 'المنتجات الأعلى مساهمة في حجم الإيرادات')
                          : 'المنتجات الأعلى مساهمة في حجم الإيرادات',
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              if (backendMode && products.length > 4)
                GestureDetector(
                  onTap: () => setState(
                    () => _showAllTopProducts = !_showAllTopProducts,
                  ),
                  child: Text(
                    _showAllTopProducts
                        ? 'إخفاء المنتجات الإضافية ↑'
                        : 'عرض بقية المنتجات ↓',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF005B41),
                    ),
                  ),
                ),
            ],
          ),

          const SizedBox(height: 16),

          if (backendMode && products.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Text('لا تتوفر بيانات منتجات كافية لعرض قائمة فعلية.', style: TextStyle(fontSize: 11, color: Color(0xFF64748B))),
            )
          else
            for (final p in visibleProducts) ...[
              _buildDesktopProductItem(p),
              if (p != visibleProducts.last) const SizedBox(height: 12),
            ],

          const SizedBox(height: 16),

          // Bottom button: استعراض كافة المنتجات (184 منتج نشط)
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: backendMode && products.length > 4
                  ? () => setState(() => _showAllTopProducts = !_showAllTopProducts)
                  : null,
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Color(0xFFE2E8F0)),
                backgroundColor: const Color(0xFFF8FAFC),
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              icon: const Icon(Icons.format_list_bulleted_rounded,
                  size: 16, color: Color(0xFF475569)),
              label: Text(
                !backendMode
                    ? 'القائمة الكاملة غير متاحة في المعاينة'
                    : products.isEmpty
                        ? 'لا توجد منتجات متاحة في نتائج التحليل'
                        : remainingProducts > 0
                            ? 'عرض بقية المنتجات ($remainingProducts)'
                            : _showAllTopProducts
                                ? 'إخفاء المنتجات الإضافية'
                                : 'تم عرض المنتجات المتاحة (${products.length})',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF334155),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildDesktopProductItem(Map<String, Object> p) {
    return _InteractiveDesktopProductItem(p: p);
  }

  Widget _buildSalesTrendColumn() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 10,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          'اتجاه المبيعات الزمني',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                        Text(
                          widget.backendDashboard == null ? 'وتيرة نمو إيجابية مستمرة (+14.2%)' : _backendTrendChangeText(),
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: widget.backendDashboard == null || (_backendTrendValues.length >= 2 && _backendTrendValues.last >= _backendTrendValues.first) ? Color(0xFF059669) : Color(0xFFDC2626),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 2),
                    Text(
                      widget.backendDashboard == null ? 'تطور الإيرادات الشهرية خلال النصف الأول من 2024' : _backendTrendDescription(),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),

              // Period Toggle (أسبوعي | شهري | ربعي)
              Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildDesktopPeriodBtn('quarterly', 'ربعي'),
                    _buildDesktopPeriodBtn('monthly', 'شهري'),
                    _buildDesktopPeriodBtn('weekly', 'أسبوعي'),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // Tooltip simulation card at the top
          Align(
            alignment: Alignment.centerLeft,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFF0F172A),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.backendDashboard == null ? '• يونيو 2024 (الذروة)' : (_backendTrendValues.isEmpty ? '• الاتجاه الزمني غير متاح' : '• ${_backendTrendLabels[_backendTrendValues.indexOf(_backendTrendValues.reduce((a, b) => a > b ? a : b))]} (أعلى قيمة مرصودة)'),
                    style: const TextStyle(fontSize: 10, color: Color(0xFF94A3B8), fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    widget.backendDashboard == null ? '372,500 ر.س' : (_backendTrendValues.isEmpty ? 'غير متاح' : _formatBackendNumber(_backendTrendValues.reduce((a, b) => a > b ? a : b), decimals: _backendTrendValues.reduce((a, b) => a > b ? a : b) == _backendTrendValues.reduce((a, b) => a > b ? a : b).roundToDouble() ? 0 : 2)),
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: Colors.white),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    widget.backendDashboard == null ? '8,920 وحدة مباعة • نمو شهري 8.0%' : (_backendTrend == null ? 'لا تتوفر قيم زمنية كافية' : '${_backendTrend!.valueLabel} • ${_backendTrend!.labels.length} فترة'),
                    style: const TextStyle(fontSize: 9, color: Color(0xFF6EE7B7)),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 10),

          // Spline Line & Area Chart (Interactive on hover/scrub)
          LayoutBuilder(
            builder: (context, constraints) {
              return MouseRegion(
                cursor: SystemMouseCursors.precise,
                onHover: (event) =>
                    _updateTrendHover(event.localPosition, constraints.maxWidth),
                onExit: (_) => setState(() => _trendHoverIdx = null),
                child: GestureDetector(
                  onPanUpdate: (details) => _updateTrendHover(
                      details.localPosition, constraints.maxWidth),
                  onPanEnd: (_) => setState(() => _trendHoverIdx = null),
                  child: SizedBox(
                    height: 170,
                    width: double.infinity,
                    child: CustomPaint(
                      painter: SalesTrendPainter(
                        isMonthly: _trendPeriod == 'monthly',
                        values: widget.backendDashboard == null ? null : _backendTrendValues,
                        hoverIdx: _trendHoverIdx,
                        hoverTooltip: _trendHoverIdx != null ? _getTrendTooltip(_trendHoverIdx!) : null,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),

          const SizedBox(height: 10),

          // X-Axis Labels with values
          if (widget.backendDashboard == null)
            const Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Flexible(child: Text('يناير (240 ألف)', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 10, color: Color(0xFF64748B)))),
              Flexible(child: Text('فبراير (280 ألف)', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 10, color: Color(0xFF64748B)))),
              Flexible(child: Text('مارس (295 ألف)', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 10, color: Color(0xFF64748B)))),
              Flexible(child: Text('أبريل (310 ألف)', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 10, color: Color(0xFF64748B)))),
              Flexible(child: Text('مايو (345 ألف)', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 10, color: Color(0xFF64748B)))),
              Flexible(child: Text('يونيو (372.5 ألف)', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF005B41)))),
            ])
          else if (_backendTrendLabels.isEmpty)
            const Text('لا تتوفر فترات زمنية كافية', style: TextStyle(fontSize: 10, color: Color(0xFF64748B)))
          else
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              for (int i = 0; i < _backendTrendLabels.length; i++)
                Flexible(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 1), child: Text(
                  '${_backendTrendLabels[i]} (${_formatBackendNumber(_backendTrendValues[i], decimals: _backendTrendValues[i] == _backendTrendValues[i].roundToDouble() ? 0 : 1)})',
                  maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 10, fontWeight: i == _backendTrendLabels.length - 1 ? FontWeight.bold : FontWeight.normal, color: i == _backendTrendLabels.length - 1 ? const Color(0xFF005B41) : const Color(0xFF64748B)),
                ))),
            ]),

          const SizedBox(height: 14),

          // Legend & Options
          Wrap(
            spacing: 20,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                      width: 10, height: 10, color: const Color(0xFF005B41)),
                  const SizedBox(width: 6),
                  Text(widget.backendDashboard == null ? 'إيراد المبيعات الإجمالي' : (_backendTrend?.valueLabel ?? 'المبيعات'),
                      style: const TextStyle(fontSize: 11, color: Color(0xFF475569))),
                ],
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                      width: 10,
                      height: 3,
                      color: const Color(0xFF059669)),
                  const SizedBox(width: 6),
                  Text(widget.backendDashboard == null ? 'متوسط النمو الأسبوعي (+3.4%)' : (_backendTrend?.unit ?? 'بيانات زمنية'),
                      style: const TextStyle(fontSize: 11, color: Color(0xFF475569))),
                ],
              ),
              const Text(
                'تخصيص الفترات والمؤشرات ⚙',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF64748B),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDesktopPeriodBtn(String id, String label) {
    final active = _trendPeriod == id;
    return GestureDetector(
      onTap: () { if (widget.backendDashboard == null) setState(() => _trendPeriod = id); },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        decoration: BoxDecoration(
          color: active ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
          boxShadow: active
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 4,
                  )
                ]
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: active ? FontWeight.bold : FontWeight.w500,
            color: active ? const Color(0xFF0F172A) : const Color(0xFF64748B),
          ),
        ),
      ),
    );
  }

  // ==========================================
  // OPERATIONAL ROW (3 Cards Grid)
  // ==========================================
  Widget _buildOperationalRow() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Card 1: نظرة عامة على المخزون
        Expanded(
          child: _buildOperationalInventoryCard(),
        ),
        const SizedBox(width: 16),

        // Card 2: تنبيهات تحتاج إلى انتباهك
        Expanded(
          child: _buildOperationalAlertsCard(),
        ),
        const SizedBox(width: 16),

        // Card 3: التوصيات الذكية (AI Insights)
        Expanded(
          child: _buildOperationalAiInsightsCard(),
        ),
      ],
    );
  }

  Widget _buildOperationalInventoryCard() {
    final backendMode = widget.backendDashboard != null;
    final inventory = _backendSection('inventory_summary');
    final productCount = _backendNumber(inventory?['product_count']);
    final knownCount = _backendNumber(inventory?['known_stock_count']);
    final reviewCount = (_backendNumber(inventory?['out_of_stock_count']) ?? 0) +
        (_backendNumber(inventory?['low_stock_count']) ?? 0) +
        (_backendNumber(inventory?['negative_stock_count']) ?? 0);
    final stockNote = inventory?['message']?.toString();
    final coverage = productCount != null && productCount > 0 && knownCount != null
        ? (knownCount / productCount).clamp(0.0, 1.0).toDouble()
        : 0.0;
    final statusLabel = !backendMode
        ? 'مستقر'
        : inventory == null || inventory['available'] != true
            ? 'غير متاح'
            : reviewCount > 0 ? 'يحتاج مراجعة' : 'حسب البيانات';
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'نظرة عامة على المخزون',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF0F172A),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFECFDF5),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  statusLabel,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: backendMode && reviewCount > 0
                        ? const Color(0xFFE11D48)
                        : const Color(0xFF065F46),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            backendMode
                ? (stockNote?.isNotEmpty == true ? stockNote! : 'لا تتوفر تفاصيل مخزون كافية في الملف.')
                : 'الرصيد المحسوب وفقاً لأحدث البيانات المدخلة',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
          ),
          const SizedBox(height: 14),

          // 3 Metrics
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildMetricColumn(
                  backendMode ? (productCount == null ? 'غير متاح' : _formatBackendNumber(productCount)) : '342',
                  'إجمالي الأصناف', color: const Color(0xFF0F172A)),
              Container(width: 1, height: 35, color: const Color(0xFFE2E8F0)),
              _buildMetricColumn(
                  backendMode ? _formatBackendNumber(reviewCount) : '14',
                  'تحتاج مراجعة', color: const Color(0xFFDC2626)),
              Container(width: 1, height: 35, color: const Color(0xFFE2E8F0)),
              _buildMetricColumn(
                  backendMode ? 'غير متاح' : '4.2x', 'دوران المخزون',
                  color: const Color(0xFF0F172A)),
            ],
          ),

          const SizedBox(height: 14),

          // Progress bar: كفاءة التوزيع اللوجستي 92% ممتازة
          Row(
            children: [
              Expanded(
                child: Text(backendMode ? 'تغطية بيانات المخزون' : 'كفاءة التوزيع اللوجستي',
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 10, color: Color(0xFF64748B))),
              ),
              const SizedBox(width: 8),
              Text(backendMode
                      ? (productCount == null || knownCount == null || productCount <= 0
                          ? 'غير متاح'
                          : '${(coverage * 100).toStringAsFixed(1)}%')
                      : '92% ممتازة',
                  style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF059669))),
            ],
          ),
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: backendMode ? coverage : 0.92,
              minHeight: 6,
              backgroundColor: const Color(0xFFE2E8F0),
              valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF005B41)),
            ),
          ),

          const SizedBox(height: 14),

          // Action link
          GestureDetector(
            onTap: widget.onViewInventoryDetails,
            child: const Text(
              'عرض تحليل المخزون المفصل ←',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: Color(0xFF005B41),
              ),
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildMetricColumn(String val, String label, {required Color color}) {
    return Expanded(
      child: Column(
        children: [
          Text(val,
              style: TextStyle(
                  fontSize: 18, fontWeight: FontWeight.w900, color: color)),
          const SizedBox(height: 2),
          Text(label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 9, color: Color(0xFF64748B))),
        ],
      ),
    );
  }

  Widget _buildOperationalAlertsCard() {
    final backendMode = widget.backendDashboard != null;
    final alerts = _backendItems('alerts');
    final visibleAlerts = _showAllAlerts
        ? alerts
        : alerts.take(2).toList(growable: false);
    final urgentCount = alerts.where((item) {
      final severity = (item['severity'] ?? '').toString().toLowerCase();
      return severity == 'critical' || severity == 'urgent' || severity == 'high';
    }).length;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'تنبيهات تحتاج إلى انتباهك',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF0F172A),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF1F2),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  backendMode ? '${alerts.length} تنبيه${urgentCount > 0 ? ' • $urgentCount عاجل' : ''}' : '2 عاجل',
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFE11D48),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            backendMode
                ? (widget.backendDashboard?.section('alerts')?['title']?.toString() ?? 'التنبيهات الناتجة عن فحوصات الملف')
                : 'انحرافات حرجة تم اكتشافها بالتحليل الإحصائي',
            style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
          ),
          const SizedBox(height: 12),

          if (!backendMode) ...[
            _buildAlertItem(
              icon: Icons.warning_amber_rounded,
              iconColor: const Color(0xFFDC2626),
              title: 'انخفاض مبيعات فئة المستحضرات العشبية',
              desc: 'تراجع بنسبة 18% آخر 4 أسابيع، يُوصى بمراجعة الأسعار والحملات الترويجية.',
            ),
            const SizedBox(height: 8),
            _buildAlertItem(
              icon: Icons.inventory_2_outlined,
              iconColor: const Color(0xFF0284C7),
              title: 'احتمال نفاد رصيد 3 أصناف سريعة الحركة',
              desc: 'بناءً على معدل السحب اليومي، قد ينفد المخزون خلال 12 يوماً قبل وصول الشحنة.',
            ),
          ] else if (alerts.isEmpty)
            _buildAlertItem(
              icon: Icons.check_circle_outline,
              iconColor: const Color(0xFF059669),
              title: 'لا توجد تنبيهات مكتشفة',
              desc: 'لم ترصد فحوصات الملف الحالية ملاحظات تستوجب التنبيه.',
            )
          else ...[
            for (final entry in visibleAlerts.asMap().entries) ...[
              _buildAlertItem(
                icon: Icons.warning_amber_rounded,
                iconColor: (entry.value['severity']?.toString() == 'critical' || entry.value['severity']?.toString() == 'high') ? const Color(0xFFDC2626) : const Color(0xFF0284C7),
                title: entry.value['title']?.toString() ?? 'تنبيه تحليلي',
                desc: entry.value['message']?.toString() ?? '',
              ),
              if (entry.key < visibleAlerts.length - 1) const SizedBox(height: 8),
            ],
          ],

          const SizedBox(height: 12),

          GestureDetector(
            onTap: backendMode && alerts.length > 2
                ? () => setState(() => _showAllAlerts = !_showAllAlerts)
                : widget.onViewAlertsDetails,
            child: Text(
              backendMode && alerts.length > 2
                  ? (_showAllAlerts ? 'إخفاء التنبيهات الإضافية ↑' : 'عرض جميع التنبيهات (${alerts.length}) ←')
                  : 'عرض تفاصيل المعالجة والإجراءات ←',
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: Color(0xFF005B41),
              ),
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildAlertItem({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String desc,
  }) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFF1F5F9)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: iconColor, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  desc,
                  style: const TextStyle(
                    fontSize: 10,
                    color: Color(0xFF64748B),
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOperationalAiInsightsCard() {
    final backendMode = widget.backendDashboard != null;
    final recommendations = _backendItems('recommendations');
    final visibleRecommendations = _showAllRecommendations
        ? recommendations
        : recommendations.take(2).toList(growable: false);
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'التوصيات الذكية (AI Insights)',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF0F172A),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFECFDF5),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  backendMode ? 'نتائج التحليل' : 'محرك الذكاء الاصطناعي',
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF065F46),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            backendMode ? 'توصيات مبنية على المقاييس والفحوصات المتاحة في الملف' : 'فرص نمو وأتمتة مبرهنة بنماذج التعلم الآلي',
            style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
          ),
          const SizedBox(height: 12),

          if (!backendMode) ...[
            _buildAlertItem(
              icon: Icons.auto_awesome,
              iconColor: const Color(0xFF059669),
              title: 'تفعيل حزم العروض الترويجية المشتركة',
              desc: 'البيانات تُظهر ارتباطاً بنسبة 64% بين سيروم الهيالورونيك والغسول الرغوي؛ الجمع بينهما يرفع الإيراد 12%.',
            ),
            const SizedBox(height: 8),
            _buildAlertItem(
              icon: Icons.schedule_rounded,
              iconColor: const Color(0xFF005B41),
              title: 'إعادة جدولة طلبات التوريد للأسبوع الثالث',
              desc: 'تعديل مواعيد التوريد لتفادي تكاليف الشحن الطارئة ومواكبة دورة الصرف الشهرية.',
            ),
          ] else if (recommendations.isEmpty)
            _buildAlertItem(
              icon: Icons.info_outline_rounded,
              iconColor: const Color(0xFF64748B),
              title: 'لا توجد توصيات محددة',
              desc: 'لم تُنتج قواعد التحليل توصيات إضافية من البيانات المتاحة.',
            )
          else ...[
            for (final entry in visibleRecommendations.asMap().entries) ...[
              _buildAlertItem(
                icon: Icons.auto_awesome,
                iconColor: const Color(0xFF059669),
                title: entry.value['title']?.toString() ?? 'توصية',
                desc: entry.value['message']?.toString() ?? '',
              ),
              if (entry.key < visibleRecommendations.length - 1) const SizedBox(height: 8),
            ],
          ],

          const SizedBox(height: 12),

          GestureDetector(
            onTap: backendMode && recommendations.length > 2
                ? () => setState(() => _showAllRecommendations = !_showAllRecommendations)
                : widget.onViewAiRecommendations,
            child: Text(
              backendMode && recommendations.length > 2
                  ? (_showAllRecommendations ? 'إخفاء التوصيات الإضافية ↑' : 'عرض جميع التوصيات (${recommendations.length}) ←')
                  : 'عرض التوصيات الكاملة ومحاكاتها ←',
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: Color(0xFF005B41),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // FULL-WIDTH CARD: DATA QUALITY & INTEGRITY
  // ==========================================
  Widget _buildDataQualityCard() {
    final backendMode = widget.backendDashboard != null;
    final quality = _backendSection('data_quality');
    final dataset = widget.backendDashboard?.dataset ?? const <String, dynamic>{};
    final rows = _backendNumber(dataset['rows']);
    final columns = _backendNumber(dataset['columns_count']);
    final missing = _backendNumber(quality?['missing_cells']);
    final duplicateRows = _backendNumber(quality?['duplicate_rows']) ?? _backendNumber(dataset['duplicate_rows']);
    final missingPct = _backendNumber(quality?['missing_percentage']);
    final summary = quality?['message']?.toString();
    final issues = _backendNumber(quality?['issue_types_count']);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.verified_user_outlined,
                  color: Color(0xFF005B41), size: 22),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'جودة البيانات وسلامة الملف المرفوع',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'التحقق الهيكلي والمعياري من السجلات قبل إتمام عمليات الاحتساب',
                      style: TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              GestureDetector(
                onTap: widget.onViewDataQualityReport,
                child: const Text(
                  'عرض التقرير الفني لجودة البيانات ↗',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF005B41),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // 4 Stat Boxes in Row
          Row(
            children: [
              // 14,820 سطر
              Expanded(
                child: _buildDataQualityBox(
                  value: backendMode ? (rows == null ? 'غير متاح' : '${_formatBackendNumber(rows)} صف') : '14,820 سطر',
                  caption: backendMode ? 'إجمالي صفوف الملف' : 'أسطر سليمة (99.8%)',
                  icon: Icons.check_circle_outline,
                  color: const Color(0xFF059669),
                ),
              ),
              const SizedBox(width: 12),

              // 18 عمود مكتمل
              Expanded(
                child: _buildDataQualityBox(
                  value: backendMode ? (columns == null ? 'غير متاح' : '${_formatBackendNumber(columns)} عمود') : '18 عمود مكتمل',
                  caption: backendMode ? 'أعمدة الملف' : 'المخطط البياني متطابق',
                  icon: Icons.view_column_outlined,
                  color: const Color(0xFF2563EB),
                ),
              ),
              const SizedBox(width: 12),

              // 24 خلية
              Expanded(
                child: _buildDataQualityBox(
                  value: backendMode ? (missing == null ? 'غير متاح' : '${_formatBackendNumber(missing)} خلية') : '24 خلية',
                  caption: backendMode ? 'قيم مفقودة${missingPct == null ? '' : ' (${missingPct.toStringAsFixed(2)}%)'}' : 'قيم مفقودة تم استبعادها',
                  icon: Icons.filter_alt_outlined,
                  color: const Color(0xFF64748B),
                ),
              ),
              const SizedBox(width: 12),

              // 0 تكرار
              Expanded(
                child: _buildDataQualityBox(
                  value: backendMode ? (duplicateRows == null ? 'غير متاح' : '${_formatBackendNumber(duplicateRows)} صف') : '0 تكرار',
                  caption: backendMode ? 'صفوف مكررة' : 'لا توجد سجلات مكررة',
                  icon: Icons.cleaning_services_outlined,
                  color: const Color(0xFF005B41),
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // Banner inside card: مؤشر الموثوقية 99.4%
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFFF0FDF4),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFDCFCE7)),
            ),
            child: Row(
              children: [
                const Icon(Icons.shield_outlined,
                    size: 16, color: Color(0xFF005B41)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    backendMode
                        ? '${summary?.isNotEmpty == true ? summary! : 'لا تتوفر تفاصيل إضافية عن جودة البيانات.'} ${issues == null ? '' : 'عدد أنواع الملاحظات: ${issues.toInt()}.'}'
                        : 'مؤشر الموثوقية 99.4%: لا توجد مشاكل بنيوية أو تشوهات تؤثر على دقة وموثوقية النتائج المعروضة في هذا التقرير.',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF065F46),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildDataQualityBox({
    required String value,
    required String caption,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  caption,
                  style:
                      const TextStyle(fontSize: 10, color: Color(0xFF64748B)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // BOTTOM ACTION BUTTONS
  // ==========================================
  Widget _buildBottomActionButtons() {
    return Row(
      children: [
        // Primary: بدء سيناريو تحليل جديد
        ElevatedButton.icon(
          onPressed: widget.onUploadNewFile,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF005B41),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          icon: const Icon(Icons.play_circle_outline_rounded, size: 18),
          label: const Text(
            'بدء سيناريو تحليل جديد',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
          ),
        ),
        const SizedBox(width: 12),

        // Outlined: طباعة وحفظ التقرير (PDF)
        OutlinedButton.icon(
          onPressed: widget.onExportPdf,
          style: OutlinedButton.styleFrom(
            foregroundColor: const Color(0xFF1E293B),
            side: const BorderSide(color: Color(0xFFCBD5E1)),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          icon: const Icon(Icons.print_outlined, size: 18),
          label: const Text(
            'طباعة وحفظ التقرير (PDF)',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
          ),
        ),
        const SizedBox(width: 12),

        // Outlined: العودة إلى ملفات الرفع
        OutlinedButton.icon(
          onPressed: widget.onReturnToUpload,
          style: OutlinedButton.styleFrom(
            foregroundColor: const Color(0xFF1E293B),
            side: const BorderSide(color: Color(0xFFCBD5E1)),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          icon: const Icon(Icons.folder_open_outlined, size: 18),
          label: const Text(
            'العودة إلى ملفات الرفع',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }

  // ==========================================
  // DESKTOP FOOTER
  // ==========================================
  Widget _buildFooter() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: const BoxDecoration(
        border: Border(
          top: BorderSide(color: Color(0xFFE2E8F0), width: 1),
        ),
      ),
      child: const Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        runSpacing: 8,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.shield_outlined,
                  size: 14, color: Color(0xFF005B41)),
              SizedBox(width: 6),
              Text(
                'معتمد وممتثل لضوابط أمن البيانات المالية | سياسة الخصوصية | شروط الخدمة',
                style: TextStyle(fontSize: 11, color: Color(0xFF64748B)),
              ),
            ],
          ),
          Text(
            '© StockMind AI 2025. جميع الحقوق محفوظة لذكاء الأعمال والتحليلات المالية المتقدمة.',
            style: TextStyle(fontSize: 11, color: Color(0xFF64748B)),
          ),
        ],
      ),
    );
  }
}

class _InteractiveDesktopKpiCard extends StatefulWidget {
  final String title;
  final String value;
  final String unit;
  final String? subtitle;
  final String? badgeText;
  final Color? badgeBg;
  final Color? badgeColor;
  final String? extraTag;
  final IconData icon;
  final Color iconBg;
  final Color iconColor;

  const _InteractiveDesktopKpiCard({
    required this.title,
    required this.value,
    required this.unit,
    this.subtitle,
    this.badgeText,
    this.badgeBg,
    this.badgeColor,
    this.extraTag,
    required this.icon,
    required this.iconBg,
    required this.iconColor,
  });

  @override
  State<_InteractiveDesktopKpiCard> createState() =>
      _InteractiveDesktopKpiCardState();
}

class _InteractiveDesktopKpiCardState
    extends State<_InteractiveDesktopKpiCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        transform: Matrix4.translationValues(0, _isHovered ? -5 : 0, 0),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: _isHovered
                ? const Color(0xFF005B41).withValues(alpha: 0.45)
                : const Color(0xFFE2E8F0),
            width: _isHovered ? 1.5 : 1.0,
          ),
          boxShadow: [
            BoxShadow(
              color: _isHovered
                  ? const Color(0xFF005B41).withValues(alpha: 0.09)
                  : Colors.black.withValues(alpha: 0.02),
              blurRadius: _isHovered ? 16 : 8,
              offset: _isHovered ? const Offset(0, 6) : const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: widget.iconBg,
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: _isHovered
                        ? [
                            BoxShadow(
                              color: widget.iconColor.withValues(alpha: 0.3),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            )
                          ]
                        : null,
                  ),
                  child: Icon(widget.icon, color: widget.iconColor, size: 20),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    widget.title,
                    textAlign: TextAlign.end,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight:
                          _isHovered ? FontWeight.bold : FontWeight.w600,
                      color: _isHovered
                          ? const Color(0xFF0F172A)
                          : const Color(0xFF64748B),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  AnimatedDefaultTextStyle(
                    duration: const Duration(milliseconds: 200),
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                      color: _isHovered
                          ? const Color(0xFF005B41)
                          : const Color(0xFF0F172A),
                    ),
                    child: Text(widget.value),
                  ),
                  if (widget.unit.isNotEmpty) ...[
                    const SizedBox(width: 6),
                    Text(
                      widget.unit,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF64748B),
                      ),
                    ),
                  ],
                  if (widget.badgeText != null) ...[
                    const SizedBox(width: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: widget.badgeBg ?? const Color(0xFFD1FAE5),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        widget.badgeText!,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: widget.badgeColor ?? const Color(0xFF065F46),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 10),
            if (widget.extraTag != null)
              Text(
                widget.extraTag!,
                style: const TextStyle(
                  fontSize: 11,
                  color: Color(0xFF64748B),
                  fontWeight: FontWeight.w500,
                ),
              )
            else if (widget.subtitle != null)
              Text(
                widget.subtitle!,
                style: const TextStyle(
                  fontSize: 11,
                  color: Color(0xFF94A3B8),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _InteractiveDesktopProductItem extends StatefulWidget {
  final Map<String, Object> p;
  const _InteractiveDesktopProductItem({required this.p});

  @override
  State<_InteractiveDesktopProductItem> createState() =>
      _InteractiveDesktopProductItemState();
}

class _InteractiveDesktopProductItemState
    extends State<_InteractiveDesktopProductItem> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final p = widget.p;
    final rank = p['rank'] as int;
    final isTop = p['isTop'] as bool;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutCubic,
        transform: Matrix4.translationValues(0, _isHovered ? -2 : 0, 0),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: _isHovered ? Colors.white : const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: _isHovered
                ? const Color(0xFF005B41).withValues(alpha: 0.45)
                : const Color(0xFFF1F5F9),
            width: _isHovered ? 1.5 : 1.0,
          ),
          boxShadow: _isHovered
              ? [
                  BoxShadow(
                    color: const Color(0xFF005B41).withValues(alpha: 0.08),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: isTop
                        ? const Color(0xFF005B41)
                        : (_isHovered
                            ? const Color(0xFFCBD5E1)
                            : const Color(0xFFE2E8F0)),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    '$rank',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: isTop ? Colors.white : const Color(0xFF475569),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    p['title'] as String,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: _isHovered
                          ? const Color(0xFF005B41)
                          : const Color(0xFF0F172A),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  p['price'] as String,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF0F172A),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: Text(
                    p['quantity'] as String,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style:
                        const TextStyle(fontSize: 10, color: Color(0xFF64748B)),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  p['share'] as String,
                  style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF475569)),
                ),
              ],
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: p['progress'] as double,
                minHeight: 5,
                backgroundColor: const Color(0xFFE2E8F0),
                valueColor:
                    const AlwaysStoppedAnimation<Color>(Color(0xFF005B41)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

