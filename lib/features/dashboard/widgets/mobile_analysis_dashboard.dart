import 'package:flutter/material.dart';
import '../../../core/models/analysis_result_model.dart';
import '../../analysis/models/dashboard_chart_data.dart';
import '../../analysis/widgets/stockmind_logo_icon.dart';
import 'charts/backend_chart_spec.dart';
import 'dashboard_chart_painters.dart';
import 'charts/charts.dart';
import '../../alerts_recommendations/widgets/alerts_recommendations_content.dart';
import '../../smart_analyst/screens/smart_analyst_screen.dart';
import '../../smart_analyst/widgets/smart_analyst_theme.dart';

/// Mobile Dashboard 1: لوحة نتائج التحليل (Overview / Analysis Dashboard for Mobile)
/// Matches Image 1 precisely.
class MobileAnalysisDashboard extends StatefulWidget {
  final AnalysisResultModel? result;
  final DashboardChartData? chartData;
  final BackendDashboardData? backendDashboard;
  final String? backendFileName;
  final VoidCallback? onUploadNewFile;
  final VoidCallback? onExportReport;
  final VoidCallback? onViewInventoryDetails;
  final VoidCallback? onViewAlertsDetails;
  final VoidCallback? onViewDataQualityDetails;
  final VoidCallback? onViewAllProducts;
  final ValueChanged<int>? onNavTabChanged;
  final int currentNavIndex;

  const MobileAnalysisDashboard({
    super.key,
    this.result,
    this.chartData,
    this.backendDashboard,
    this.backendFileName,
    this.onUploadNewFile,
    this.onExportReport,
    this.onViewInventoryDetails,
    this.onViewAlertsDetails,
    this.onViewDataQualityDetails,
    this.onViewAllProducts,
    this.onNavTabChanged,
    this.currentNavIndex = 0,
  });

  @override
  State<MobileAnalysisDashboard> createState() =>
      _MobileAnalysisDashboardState();
}

class _MobileAnalysisDashboardState extends State<MobileAnalysisDashboard> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  bool _showAllTopProducts = false;
  bool _showAllMobileInsights = false;

  Map<String, dynamic>? _backendSection(String id) => widget.backendDashboard?.section(id);

  List<Map<String, dynamic>> _backendItems(String id) => widget.backendDashboard?.sectionItems(id) ?? const <Map<String, dynamic>>[];

  num? _backendNumber(Object? value) => value is num ? value : null;

  String _formatBackendNumber(num value, {int decimals = 0}) {
    final raw = decimals == 0 && value == value.roundToDouble() ? value.toInt().toString() : value.toStringAsFixed(decimals);
    return raw.replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (match) => ',');
  }

  BackendChartSpec? get _backendTrend => widget.backendDashboard?.chart('sales_trend');
  List<double> get _backendTrendValues => _backendTrend?.values ?? const <double>[];
  List<String> get _backendTrendLabels => _backendTrend?.labels ?? const <String>[];

  String _backendTrendChangeText() {
    final values = _backendTrendValues;
    if (values.length < 2 || values.first == 0) return 'لا تتوفر مقارنة زمنية';
    final change = (values.last - values.first) / values.first.abs() * 100;
    return 'التغير: ${change > 0 ? '+' : ''}${change.toStringAsFixed(1)}%';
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
  String _trendPeriod = 'monthly';
  late int _navIndex;
  int? _trendHoverIdx;

  void _updateTrendHover(Offset localPos, double width) {
    if (width <= 0) return;
    final count = widget.backendDashboard == null ? 6 : _backendTrendValues.length;
    if (count < 2) return;
    final slotW = width / (count - 1);
    final rawIdx = (localPos.dx / slotW).round().clamp(0, count - 1);
    final idx = widget.backendDashboard == null ? (count - 1) - rawIdx : rawIdx;
    if (_trendHoverIdx != idx) setState(() => _trendHoverIdx = idx);
  }

  String? _getTrendTooltip(int idx) {
    if (widget.backendDashboard != null) {
      final values = _backendTrendValues;
      final labels = _backendTrendLabels;
      if (idx < 0 || idx >= values.length || idx >= labels.length) return null;
      return '${labels[idx]}: ${_formatBackendNumber(values[idx], decimals: values[idx] == values[idx].roundToDouble() ? 0 : 2)}';
    }
    const months = ['يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو'];
    final vals = _trendPeriod == 'monthly' ? ['240,000', '265,000', '280,000', '310,000', '345,000', '372,500'] : ['52,000', '58,000', '64,000', '71,000', '78,000', '89,500'];
    if (idx < 0 || idx >= months.length) return null;
    return '${months[idx]}: ${vals[idx]} ر.س';
  }

  @override
  void initState() {
    super.initState();
    _navIndex = widget.currentNavIndex;
    _data = widget.chartData ?? DashboardChartData.fromResult(widget.result);
  }

  @override
  void didUpdateWidget(covariant MobileAnalysisDashboard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.chartData != null) {
      _data = widget.chartData!;
    } else if (oldWidget.result != widget.result) {
      _data = DashboardChartData.fromResult(widget.result);
    }
    if (oldWidget.currentNavIndex != widget.currentNavIndex) {
      _navIndex = widget.currentNavIndex;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        key: _scaffoldKey,
        drawer: _buildMobileDrawer(context),
        // drawer: _buildMobileDrawer(context),
        backgroundColor: const Color(0xFFF8FAFC),
        body: SafeArea(
          child: Column(
            children: [
              // 1. Top Header Bar
              _buildTopHeader(context),

              // 2. Scrollable Body Content
              if (_navIndex == 0)
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Header Card with File info & actions
                        _buildHeaderCard(),
                        const SizedBox(height: 14),

                        // 4 KPI Cards in 2x2 Grid
                        _buildKpiGrid(),
                        const SizedBox(height: 14),

                        // Sales Trend Card
                        _buildSalesTrendCard(),
                        const SizedBox(height: 14),

                        // Dedicated Dashboard Chart Shapes (18 separate chart widgets)
                        DashboardChartsSection(
                          data: _data,
                          isDesktop: false,
                          backendDashboard: widget.backendDashboard,
                        ),
                        const SizedBox(height: 14),

                        // Top Performing Products Card
                        _buildTopProductsCard(),
                        const SizedBox(height: 14),

                        // Inventory Overview Card
                        _buildInventoryCard(),
                        const SizedBox(height: 14),

                        // AI Alerts & Recommendations Card
                        _buildAiAlertsCard(),
                        const SizedBox(height: 14),

                        // Smart Analyst AI Interactive Card
                        // _buildSmartAnalystHeroCard(context),
                        const SizedBox(height: 14),

                        // Data Quality Summary Card
                        _buildDataQualityCard(),
                        const SizedBox(height: 18),

                        // Big CTA: Upload New File / Another Analysis
                        _buildUploadCtaButton(),
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                )
              else if (_navIndex == 1)
                _buildEmptyMobileTab(
                  'تحليل المبيعات',
                  Icons.point_of_sale_rounded,
                  'هذا القسم فارغ حالياً، وسيتم تفعيله والعمل عليه لاحقاً.',
                )
              else if (_navIndex == 2)
                _buildEmptyMobileTab(
                  'تحليل المخزون',
                  Icons.storefront_rounded,
                  'هذا القسم فارغ حالياً، وسيتم تفعيله والعمل عليه لاحقاً.',
                )
              else if (_navIndex == 3)
                Expanded(
                  child: AlertsRecommendationsContent(
                    fileName: widget.backendFileName ?? 'sales_data.xlsx',
                    onNavigateToProduct: (sku) =>
                        setState(() => _navIndex = 0),
                  ),
                )
              else
                _buildEmptyMobileTab(
                  'المزيد',
                  Icons.tune_rounded,
                  'هذا القسم فارغ حالياً، وسيتم تفعيله والعمل عليه لاحقاً.',
                ),

              // 3. Bottom Navigation Bar
              _buildBottomNavigationBar(),
            ],
          ),
        ),
      ),
    );
  }

  // ==========================================
  // TOP BAR
  // ==========================================
  Widget _buildTopHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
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
          const SizedBox(width: 8),

          // Analysis Complete Badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFFD1FAE5),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFA7F3D0)),
            ),
            child: const FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.circle, size: 6, color: Color(0xFF059669)),
                  SizedBox(width: 4),
                  Text(
                    'اكتمل التحليل',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF065F46),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const Spacer(),

          // Brand Logo & Title
          const Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'StockMind AI',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF0F172A),
                          letterSpacing: -0.3,
                        ),
                      ),
                      Text(
                        'Overview',
                        style: TextStyle(
                          fontSize: 10,
                          color: Color(0xFF64748B),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(width: 8),
                  StockMindLogoIcon(size: 28, borderRadius: 6),
                ],
              ),
            ),
          ),

          const SizedBox(width: 6),


          // Menu button
          IconButton(
            icon: const Icon(Icons.menu_rounded, color: Color(0xFF1E293B)),
            onPressed: () {
              _scaffoldKey.currentState?.openDrawer();
            },
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // HEADER CARD
  // ==========================================
  Widget _buildHeaderCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Icon
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFDBEAFE)),
                ),
                child: const Icon(
                  Icons.insert_drive_file_outlined,
                  color: Color(0xFF2563EB),
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'لوحة نتائج التحليل',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'نظرة شاملة على أداء المبيعات والتوصيات الذكية',
                      style: TextStyle(
                        fontSize: 11,
                        color: Color(0xFF64748B),
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // File badge & date range
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              // File pill
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: const Color(0xFFECFDF5),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFA7F3D0)),
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.check_circle_outline_rounded,
                        size: 14,
                        color: Color(0xFF059669),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        '${widget.backendFileName ?? _data.fileName} • اكتمل التحليل',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF065F46),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Date range pill
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.calendar_today_outlined,
                        size: 13,
                        color: Color(0xFF64748B),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        widget.backendDashboard == null ? '01 يناير - 30 يونيو 2024' : _backendPeriodLabel(),
                        style: const TextStyle(
                          fontSize: 11,
                          color: Color(0xFF475569),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // Action Buttons: + تحليل جديد & تصدير التقرير
          Row(
            children: [
              // Primary Dark Teal Button
              Expanded(
                flex: 6,
                child: ElevatedButton.icon(
                  onPressed: widget.onUploadNewFile,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF005B41),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      'تحليل جديد',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),

              // Outlined Export Button
              Expanded(
                flex: 5,
                child: OutlinedButton.icon(
                  onPressed: widget.onExportReport,
                  style: OutlinedButton.styleFrom(
                    backgroundColor: const Color(0xFFEFF6FF),
                    foregroundColor: const Color(0xFF1E293B),
                    side: const BorderSide(color: Color(0xFFBFDBFE)),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  icon: const Icon(
                    Icons.file_upload_outlined,
                    size: 16,
                    color: Color(0xFF2563EB),
                  ),
                  label: const FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      'تصدير التقرير',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ==========================================
  // 4 KPI CARDS (2x2)
  // ==========================================
  Widget _buildKpiGrid() {
    return Column(
      children: [
        Row(
          children: [
            // KPI 1: إجمالي المبيعات
            Expanded(
              child: _buildSingleKpiCard(
                title: 'إجمالي المبيعات',
                value: _backendMetricValue('total_sales', '1,842,500'),
                unit: _backendMetricUnit('total_sales', 'ر.س'),
                badgeText: widget.backendDashboard == null ? '↑ +14.2%' : null,
                badgeBg: widget.backendDashboard == null ? const Color(0xFFD1FAE5) : null,
                badgeColor: widget.backendDashboard == null ? const Color(0xFF065F46) : null,
                icon: Icons.storefront_outlined,
                iconBg: const Color(0xFFE0F2FE),
                iconColor: const Color(0xFF0284C7),
              ),
            ),
            const SizedBox(width: 12),

            // KPI 2: الكمية المباعة
            Expanded(
              child: _buildSingleKpiCard(
                title: 'الكمية المباعة',
                value: _backendMetricValue('total_quantity_sold', '42,650'),
                unit: _backendMetricUnit('total_quantity_sold', 'قطعة'),
                subtitle: widget.backendDashboard == null ? 'حجم معدل تصاعدي' : null,
                icon: Icons.shopping_bag_outlined,
                iconBg: const Color(0xFFF1F5F9),
                iconColor: const Color(0xFF475569),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            // KPI 3: مجمل الربح
            Expanded(
              child: _buildSingleKpiCard(
                title: 'مجمل الربح',
                value: _backendMetricValue('profit', '534,325'),
                unit: _backendMetricUnit('profit', 'ر.س'),
                subtitle: widget.backendDashboard == null ? 'هامش ربح تقديري' : null,
                icon: Icons.payments_outlined,
                iconBg: const Color(0xFFE0F2FE),
                iconColor: const Color(0xFF0284C7),
              ),
            ),
            const SizedBox(width: 12),

            // KPI 4: هامش مجمل الربح
            Expanded(
              child: _buildSingleKpiCard(
                title: widget.backendDashboard == null ? 'هامش مجمل الربح' : 'هامش الربح',
                value: widget.backendDashboard == null ? '29.0%' : _backendMetricValue('gross_margin_percentage', 'غير متاح'),
                unit: '',
                badgeText: widget.backendDashboard == null ? '✓ ضمن الهدف' : null,
                badgeBg: widget.backendDashboard == null ? const Color(0xFFD1FAE5) : null,
                badgeColor: widget.backendDashboard == null ? const Color(0xFF065F46) : null,
                icon: Icons.percent_rounded,
                iconBg: const Color(0xFFEDE9FE),
                iconColor: const Color(0xFF7C3AED),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSingleKpiCard({
    required String title,
    required String value,
    required String unit,
    String? subtitle,
    String? badgeText,
    Color? badgeBg,
    Color? badgeColor,
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
  }) {
    return _InteractiveMobileKpiCard(
      title: title,
      value: value,
      unit: unit,
      subtitle: subtitle,
      badgeText: badgeText,
      badgeBg: badgeBg,
      badgeColor: badgeColor,
      icon: icon,
      iconBg: iconBg,
      iconColor: iconColor,
    );
  }

  // ==========================================
  // SALES TREND CARD
  // ==========================================
  Widget _buildSalesTrendCard() {
    return Container(
      padding: const EdgeInsets.all(16),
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
          // Header: Title, positive badge, and period toggle
          Row(
            children: [
              // Period Toggle (شهري / أسبوعي)
              Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildTrendPeriodBtn('weekly', 'أسبوعي'),
                    _buildTrendPeriodBtn('monthly', 'شهري'),
                  ],
                ),
              ),

              const SizedBox(width: 8),

              // Title and badge
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Text(
                      'اتجاه المبيعات',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      widget.backendDashboard == null ? 'ارتفاع إيجابي (+14.2%)' : _backendTrendChangeText(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: widget.backendDashboard == null || (_backendTrendValues.length >= 2 && _backendTrendValues.last >= _backendTrendValues.first) ? const Color(0xFF059669) : const Color(0xFFDC2626)),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Peak indicator tag
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerRight,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  widget.backendDashboard == null ? '372,500 ر.س' : (_backendTrendValues.isEmpty ? 'غير متاح' : _formatBackendNumber(_backendTrendValues.reduce((a, b) => a > b ? a : b), decimals: _backendTrendValues.reduce((a, b) => a > b ? a : b) == _backendTrendValues.reduce((a, b) => a > b ? a : b).roundToDouble() ? 0 : 2)),
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: Color(0xFF0F172A)),
                ),
                const SizedBox(width: 6),
                Text(
                  widget.backendDashboard == null ? 'أعلى ذروة بيع (يناير)' : (_backendTrendValues.isEmpty ? 'لا تتوفر ذروة' : 'أعلى قيمة: ${_backendTrendLabels[_backendTrendValues.indexOf(_backendTrendValues.reduce((a, b) => a > b ? a : b))]}'),
                  style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                ),
                const SizedBox(width: 6),
                Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: Color(0xFF005B41),
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 8),

          // Curved Area Line Chart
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
                    height: 140,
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

          const SizedBox(height: 6),

          // X-Axis labels: use the periods returned by Django in real-analysis mode.
          if (widget.backendDashboard == null)
            const Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Flexible(child: Text('يناير', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 10, color: Color(0xFF64748B)))),
              Flexible(child: Text('فبراير', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 10, color: Color(0xFF64748B)))),
              Flexible(child: Text('مارس', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 10, color: Color(0xFF64748B)))),
              Flexible(child: Text('أبريل', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 10, color: Color(0xFF64748B)))),
              Flexible(child: Text('مايو', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 10, color: Color(0xFF64748B)))),
              Flexible(child: Text('يونيو', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF005B41)))),
            ])
          else if (_backendTrendLabels.isEmpty)
            const Text('لا تتوفر فترات زمنية كافية', style: TextStyle(fontSize: 10, color: Color(0xFF64748B)))
          else
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              for (int i = 0; i < _backendTrendLabels.length; i++)
                Flexible(child: Text(_backendTrendLabels[i], maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 10, fontWeight: i == _backendTrendLabels.length - 1 ? FontWeight.bold : FontWeight.normal, color: i == _backendTrendLabels.length - 1 ? const Color(0xFF005B41) : const Color(0xFF64748B)))),
            ]),
        ],
      ),
    );
  }

  Widget _buildTrendPeriodBtn(String id, String label) {
    final active = _trendPeriod == id;
    return GestureDetector(
      onTap: () { if (widget.backendDashboard == null) setState(() => _trendPeriod = id); },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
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
  // TOP PERFORMING PRODUCTS CARD
  // ==========================================
  Widget _buildTopProductsCard() {
    final backendMode = widget.backendDashboard != null;
    final source = _backendItems('top_products');
    final rankingValues = source
        .map((item) => _backendNumber(item['ranking_value']) ?? 0)
        .where((value) => value > 0)
        .toList(growable: false);
    final maxRanking = rankingValues.isEmpty
        ? 0.0
        : rankingValues.reduce((a, b) => a > b ? a : b);
    final products = backendMode
        ? source.asMap().entries.map((entry) {
            final item = entry.value;
            final ranking = _backendNumber(item['ranking_value']) ?? 0;
            final sales = _backendNumber(item['sales_amount']);
            final quantity = _backendNumber(item['quantity_sold']);
            return <String, Object>{
              'rank': entry.key + 1,
              'title': item['title']?.toString() ?? 'منتج غير مسمى',
              'price': sales == null ? 'غير متاح' : _formatBackendNumber(sales, decimals: sales == sales.roundToDouble() ? 0 : 2),
              'sales': quantity == null ? 'الكمية غير متاحة' : 'الكمية: ${_formatBackendNumber(quantity)}',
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
        : <Map<String, Object>>[
            {'rank': 1, 'title': 'سيروم الهيالورونيك 50 مل', 'price': '312,400 ر.س', 'sales': 'المبيعات: 4,800 قطعة', 'share': '88% من الحصة', 'progress': 0.88, 'isTop': true},
            {'rank': 2, 'title': 'كريم الترطيب الليلي', 'price': '245,100 ر.س', 'sales': 'المبيعات: 3,210 قطعة', 'share': '68% من الحصة', 'progress': 0.68, 'isTop': false},
            {'rank': 3, 'title': 'غسول البشرة الرغوي', 'price': '189,600 ر.س', 'sales': 'المبيعات: 5,400 قطعة', 'share': '52% من الحصة', 'progress': 0.52, 'isTop': false},
          ];
    final visibleProducts = backendMode && !_showAllTopProducts
        ? products.take(3).toList(growable: false)
        : products;
    final remainingProducts = products.length - visibleProducts.length;

    return Container(
      padding: const EdgeInsets.all(16),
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
          // Header with Title & "عرض الكل ←"
          Row(
            children: [
              const Expanded(
                child: Text(
                  'أفضل المنتجات أداءً',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF0F172A),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              if (backendMode && products.length > 3)
                GestureDetector(
                  onTap: () => setState(
                    () => _showAllTopProducts = !_showAllTopProducts,
                  ),
                  child: Text(
                    _showAllTopProducts ? 'إخفاء الإضافية ↑' : 'عرض البقية ↓',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF005B41),
                    ),
                  ),
                ),
            ],
          ),

          const SizedBox(height: 14),

          // Product Items
          if (products.isEmpty && backendMode)
            const Padding(padding: EdgeInsets.symmetric(vertical: 12), child: Text('لا تتوفر بيانات منتجات كافية لعرض قائمة فعلية.', style: TextStyle(fontSize: 11, color: Color(0xFF64748B))))
          else
            for (final p in visibleProducts) ...[
            _buildProductRow(
              rank: p['rank'] as int,
              title: p['title'] as String,
              price: p['price'] as String,
              sales: p['sales'] as String,
              share: p['share'] as String,
              progress: p['progress'] as double,
              isTop: p['isTop'] as bool,
            ),
            if (p != visibleProducts.last) const SizedBox(height: 12),
          ],
          if (backendMode && products.length > 3) ...[
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: TextButton.icon(
                onPressed: () => setState(() => _showAllTopProducts = !_showAllTopProducts),
                icon: Icon(_showAllTopProducts ? Icons.expand_less : Icons.expand_more, size: 18),
                label: Text(
                  remainingProducts > 0
                      ? 'عرض بقية المنتجات ($remainingProducts)'
                      : 'إخفاء المنتجات الإضافية',
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildProductRow({
    required int rank,
    required String title,
    required String price,
    required String sales,
    required String share,
    required double progress,
    required bool isTop,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFF1F5F9)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Rank badge
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color:
                      isTop ? const Color(0xFF005B41) : const Color(0xFFE2E8F0),
                  borderRadius: BorderRadius.circular(6),
                ),
                alignment: Alignment.center,
                child: Text(
                  '$rank',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: isTop ? Colors.white : const Color(0xFF475569),
                  ),
                ),
              ),
              const SizedBox(width: 8),

              // Title
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF0F172A),
                  ),
                ),
              ),
              const SizedBox(width: 6),

              // Price
              Text(
                price,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF0F172A),
                ),
              ),
            ],
          ),

          const SizedBox(height: 6),

          // Subtitle: sales units & share percentage
          Row(
            children: [
              Expanded(
                child: Text(
                  sales,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 10,
                    color: Color(0xFF64748B),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                share,
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF475569),
                ),
              ),
            ],
          ),

          const SizedBox(height: 6),

          // Progress bar
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 5,
              backgroundColor: const Color(0xFFE2E8F0),
              valueColor: const AlwaysStoppedAnimation<Color>(
                Color(0xFF005B41),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // INVENTORY OVERVIEW CARD
  // ==========================================
  String _inventoryReviewCountLabel() {
    final section = _backendSection('inventory_summary');
    if (section == null) return 'غير متاح';
    final count = (_backendNumber(section['out_of_stock_count']) ?? 0) + (_backendNumber(section['low_stock_count']) ?? 0) + (_backendNumber(section['negative_stock_count']) ?? 0);
    return _formatBackendNumber(count);
  }

  String _inventoryProductCountLabel() {
    final value = _backendNumber(_backendSection('inventory_summary')?['product_count']);
    return value == null ? 'غير متاح' : _formatBackendNumber(value);
  }

  String _inventoryProductCountDescription() {
    final section = _backendSection('inventory_summary');
    if (section == null) return 'لا تتوفر بيانات مخزون';
    final known = _backendNumber(section['known_stock_count']);
    final count = _backendNumber(section['product_count']);
    if (known == null || count == null) return 'الأرصدة غير مكتملة';
    return '$known من $count برصيد معروف';
  }

  Widget _buildInventoryCard() {
    return Container(
      padding: const EdgeInsets.all(16),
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
          // Header with store icon
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFDBEAFE)),
                ),
                child: const Icon(
                  Icons.storefront_outlined,
                  color: Color(0xFF2563EB),
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'نظرة عامة على المخزون',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'الرصيد المسجل وفق أحدث البيانات المتاحة',
                      style: TextStyle(
                        fontSize: 10,
                        color: Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // 2 Metric Boxes Side by Side
          Row(
            children: [
              // Left: تتطلب المراجعة (Red Alert Box)
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF1F2),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFFFE4E6)),
                  ),
                  child: Column(
                    children: [
                      const Text(
                        'تتطلب المراجعة',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFFE11D48),
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        widget.backendDashboard == null ? '14' : _inventoryReviewCountLabel(),
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFFE11D48),
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'نفاد وشيك أو منخفض',
                        style: TextStyle(
                          fontSize: 9,
                          color: Color(0xFF9F1239),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),

              // Right: المنتجات المسجلة (Standard Box)
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Column(
                    children: [
                      const Text(
                        'المنتجات المسجلة',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF475569),
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        widget.backendDashboard == null ? '342' : _inventoryProductCountLabel(),
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        widget.backendDashboard == null ? 'مستقرة في المستودع' : _inventoryProductCountDescription(),
                        style: const TextStyle(
                          fontSize: 9,
                          color: Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Action Button: عرض تفاصيل المخزون
          SizedBox(
            width: double.infinity,
            child: TextButton.icon(
              onPressed: widget.onViewInventoryDetails,
              style: TextButton.styleFrom(
                backgroundColor: const Color(0xFFEFF6FF),
                padding: const EdgeInsets.symmetric(vertical: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              icon: const Icon(
                Icons.inventory_2_outlined,
                size: 16,
                color: Color(0xFF2563EB),
              ),
              label: const Text(
                'عرض تفاصيل المخزون',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF2563EB),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // AI ALERTS & RECOMMENDATIONS CARD
  // ==========================================
  Widget _buildAiAlertsCard() {
    final backendMode = widget.backendDashboard != null;
    final alerts = _backendItems('alerts');
    final recommendations = _backendItems('recommendations');
    final alert = alerts.isEmpty ? null : alerts.first;
    final recommendation = recommendations.isEmpty ? null : recommendations.first;
    final severity = (alert?['severity'] ?? '').toString().toLowerCase();
    final severityLabel = severity == 'critical' || severity == 'urgent' || severity == 'high'
        ? 'عاجل'
        : severity == 'warning' || severity == 'medium'
            ? 'تنبيه'
            : 'معلومة';
    return Container(
      padding: const EdgeInsets.all(16),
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
          // Header with AI Sparkles
          const Row(
            children: [
              Icon(
                Icons.auto_awesome,
                color: Color(0xFF005B41),
                size: 18,
              ),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'تنبيهات وتوصيات الذكاء الاصطناعي',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF0F172A),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Alert 1: Priority Alert (-15%)
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF1F2),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFFFE4E6)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Octagon Warning Icon
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE11D48),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.warning_amber_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              backendMode
                                  ? (alert?['title']?.toString() ?? 'لا توجد تنبيهات مكتشفة')
                                  : 'تنبيه ذو أولوية',
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFFE11D48),
                              ),
                            ),
                          ),
                          SizedBox(width: 8),
                          Text(
                            backendMode ? severityLabel : '-15%',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFFE11D48),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 4),
                      Text(
                        backendMode
                            ? (alert?['message']?.toString() ?? 'لم ترصد فحوصات الملف تنبيهًا محددًا.')
                            : 'انخفاض ملحوظ في مبيعات فئة المستحضرات العشبية مقارنة بالشهر السابق.',
                        style: TextStyle(
                          fontSize: 11,
                          color: Color(0xFF475569),
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          if (backendMode && _showAllMobileInsights)
            for (final extraAlert in alerts.skip(1)) ...[
              const SizedBox(height: 10),
              _buildMobileInsightTile(
                title: extraAlert['title']?.toString() ?? 'تنبيه تحليلي',
                description: extraAlert['message']?.toString() ?? '',
                isAlert: true,
              ),
            ],

          const SizedBox(height: 10),

          // Alert 2: Revenue Recommendation
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF0FDF4),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFDCFCE7)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Lightbulb icon
                Icon(
                  Icons.lightbulb_outline_rounded,
                  color: Color(0xFF005B41),
                  size: 24,
                ),
                SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        backendMode
                            ? (recommendation?['title']?.toString() ?? 'لا توجد توصيات محددة')
                            : 'توصية زيادة الإيراد',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF005B41),
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        backendMode
                            ? (recommendation?['message']?.toString() ?? 'لا توجد توصية متاحة لهذا الملف.')
                            : 'إطلاق عروض ترويجية مجمعة (سيروم الهيالورونيك + غسول البشرة) لرفع متوسط قيمة السلة.',
                        style: TextStyle(
                          fontSize: 11,
                          color: Color(0xFF475569),
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          if (backendMode && _showAllMobileInsights)
            for (final extraRecommendation in recommendations.skip(1)) ...[
              const SizedBox(height: 10),
              _buildMobileInsightTile(
                title: extraRecommendation['title']?.toString() ?? 'توصية',
                description: extraRecommendation['message']?.toString() ?? '',
                isAlert: false,
              ),
            ],

          const SizedBox(height: 12),

          // Button: عرض بقية التنبيهات والتوصيات داخل البطاقة الحالية
          SizedBox(
            width: double.infinity,
            child: TextButton(
              onPressed: backendMode && (alerts.length > 1 || recommendations.length > 1)
                  ? () => setState(() => _showAllMobileInsights = !_showAllMobileInsights)
                  : widget.onViewAlertsDetails,
              style: TextButton.styleFrom(
                backgroundColor: const Color(0xFFEFF6FF),
                padding: const EdgeInsets.symmetric(vertical: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      _showAllMobileInsights
                          ? 'إخفاء بقية التنبيهات والتوصيات'
                          : 'عرض بقية التنبيهات والتوصيات',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF2563EB),
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Icon(Icons.bolt, size: 16, color: Color(0xFF2563EB)),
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
  // DATA QUALITY SUMMARY CARD
  // ==========================================
  Widget _buildMobileInsightTile({required String title, required String description, required bool isAlert}) {
    final background = isAlert ? const Color(0xFFFFF1F2) : const Color(0xFFF0FDF4);
    final border = isAlert ? const Color(0xFFFFE4E6) : const Color(0xFFDCFCE7);
    final accent = isAlert ? const Color(0xFFE11D48) : const Color(0xFF005B41);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(12), border: Border.all(color: border)),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        if (isAlert)
          Container(width: 32, height: 32, decoration: BoxDecoration(color: accent, borderRadius: BorderRadius.circular(8)), child: const Icon(Icons.warning_amber_rounded, color: Colors.white, size: 20))
        else
          Icon(Icons.lightbulb_outline_rounded, color: accent, size: 24),
        const SizedBox(width: 10),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: accent)),
          const SizedBox(height: 4),
          Text(description, style: const TextStyle(fontSize: 11, color: Color(0xFF475569), height: 1.4)),
        ])),
      ]),
    );
  }

  // ==========================================
  // DATA QUALITY SUMMARY CARD
  // ==========================================
  String _mobileQualityBadge() {
    final section = _backendSection('data_quality');
    if (section == null) return 'غير متاح';
    final issues = _backendNumber(section['issue_types_count']);
    return issues == null ? 'تم الفحص' : 'ملاحظات: ${issues.toInt()}';
  }

  String _mobileQualityRowsLabel() {
    final rows = _backendNumber(widget.backendDashboard?.dataset['rows']);
    return rows == null ? 'الصفوف: غير متاح' : 'الصفوف: ${_formatBackendNumber(rows)}';
  }

  String _mobileQualityColumnsLabel() {
    final columns = _backendNumber(widget.backendDashboard?.dataset['columns_count']);
    return columns == null ? 'الأعمدة: غير متاحة' : 'الأعمدة: ${_formatBackendNumber(columns)}';
  }


  String _mobileQualityDuplicateMissingLabel() {
    if (widget.backendDashboard == null) return '0 تكرارات غير مسجلة';
    final quality = _backendSection('data_quality');
    final duplicates = _backendNumber(quality?['duplicate_rows']);
    final missing = _backendNumber(quality?['missing_cells']);
    final duplicateText = duplicates == null
        ? 'الصفوف المكررة: غير متاح'
        : 'الصفوف المكررة: ${_formatBackendNumber(duplicates)}';
    final missingText = missing == null
        ? 'الخلايا المفقودة: غير متاح'
        : 'الخلايا المفقودة: ${_formatBackendNumber(missing)}';
    return '$duplicateText • $missingText';
  }

  Widget _buildDataQualityCard() {
    return Container(
      padding: const EdgeInsets.all(16),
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
          // Header: Title & 99.8% Accuracy Badge
          Row(
            children: [
              const Icon(
                Icons.verified_user_outlined,
                color: Color(0xFF005B41),
                size: 20,
              ),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'ملخص جودة البيانات',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF0F172A),
                  ),
                ),
              ),
              SizedBox(width: 8),
              Text(
                widget.backendDashboard == null ? 'دقة 99.8%' : _mobileQualityBadge(),
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF005B41),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // 3 Metric Badges
          Row(
            children: [
              // 14,820 سطر معالج
              Expanded(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.check_circle_outline,
                            size: 13, color: Color(0xFF059669)),
                        SizedBox(width: 4),
                        Text(
                          widget.backendDashboard == null ? '14,820 سطر معالج' : _mobileQualityRowsLabel(),
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF334155),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),

              // 18 عمود مكتمل
              Expanded(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.view_column_outlined,
                            size: 13, color: Color(0xFF2563EB)),
                        SizedBox(width: 4),
                        Text(
                          widget.backendDashboard == null ? '18 عمود مكتمل' : _mobileQualityColumnsLabel(),
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF334155),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          // 0 تكرارات غير مسجلة
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFFF0FDF4),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFDCFCE7)),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.cleaning_services_outlined,
                      size: 14, color: Color(0xFF005B41)),
                  SizedBox(width: 6),
                  Text(
                    _mobileQualityDuplicateMissingLabel(),
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF005B41),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 12),

          // Link: عرض تفاصيل جودة البيانات والتحقق ←
          Center(
            child: GestureDetector(
              onTap: widget.onViewDataQualityDetails,
              child: const Text(
                'عرض تفاصيل جودة البيانات والتحقق ←',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF005B41),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // BIG BOTTOM CTA BUTTON
  // ==========================================
  Widget _buildUploadCtaButton() {
    return ElevatedButton.icon(
      onPressed: widget.onUploadNewFile,
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF005B41),
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 14),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      icon: const Icon(Icons.upload_file_rounded, size: 20),
      label: const Text(
        'رفع ملف جديد / تحليل آخر',
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }


  // ==========================================
  // SMART ANALYST MOBILE DRAWER
  // ==========================================
  Widget _buildMobileDrawer(BuildContext context) {
    final fileName = widget.backendFileName ?? 'sales_data.xlsx';
    return Drawer(
      backgroundColor: Colors.white,
      child: SafeArea(
        child: Column(
          children: [
            // Drawer Header
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: const BoxDecoration(
                color: Color(0xFFF8FAFC),
                border: Border(
                  bottom: BorderSide(color: Color(0xFFE2E8F0)),
                ),
              ),
              child: Row(
                children: [
                  const StockMindLogoIcon(size: 32, borderRadius: 8),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text(
                          'StockMind AI',
                          style: TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.bold,
                            color: SmartAnalystTheme.primary,
                          ),
                        ),
                        Text(
                          'المحلل المالي الذكي',
                          style: TextStyle(
                            fontSize: 10.5,
                            color: Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: const Color(0xFFD1FAE5),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        Icon(Icons.circle, size: 6, color: Color(0xFF059669)),
                        SizedBox(width: 4),
                        Text(
                          'متصل',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF065F46),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Navigation List
            Expanded(
              child: ListView(
                padding:
                    const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
                children: [
                  _buildDrawerItem(
                    icon: Icons.dashboard_outlined,
                    label: 'لوحة التحليل',
                    isSelected: _navIndex == 0,
                    onTap: () {
                      Navigator.pop(context);
                      setState(() => _navIndex = 0);
                    },
                  ),
                  _buildDrawerItem(
                    icon: Icons.trending_up_rounded,
                    label: 'تحليل المبيعات',
                    isSelected: _navIndex == 1,
                    onTap: () {
                      Navigator.pop(context);
                      setState(() => _navIndex = 1);
                    },
                  ),
                  _buildDrawerItem(
                    icon: Icons.inventory_2_outlined,
                    label: 'تحليل المخزون',
                    isSelected: _navIndex == 2,
                    onTap: () {
                      Navigator.pop(context);
                      setState(() => _navIndex = 2);
                    },
                  ),
                  _buildDrawerItem(
                    icon: Icons.notifications_none_rounded,
                    label: 'التنبيهات والتوصيات',
                    badgeText: '5',
                    badgeBg: const Color(0xFFFFE4E6),
                    badgeFg: const Color(0xFFE11D48),
                    isSelected: _navIndex == 3,
                    onTap: () {
                      Navigator.pop(context);
                      setState(() => _navIndex = 3);
                    },
                  ),
                  const SizedBox(height: 4),
                  // Highlighted Smart Analyst Item
                  Container(
                    decoration: BoxDecoration(
                      color: SmartAnalystTheme.primary.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: SmartAnalystTheme.primary.withValues(alpha: 0.3),
                      ),
                    ),
                    child: ListTile(
                      leading: const Icon(
                        Icons.psychology_rounded,
                        color: SmartAnalystTheme.primary,
                        size: 22,
                      ),
                      title: const Text(
                        'المحلل الذكي',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: SmartAnalystTheme.primary,
                        ),
                      ),
                      trailing: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 7, vertical: 2),
                        decoration: BoxDecoration(
                          color: SmartAnalystTheme.primary,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Text(
                          'AI PRO',
                          style: TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => SmartAnalystScreen(
                              fileName: fileName,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 4),
                  _buildDrawerItem(
                    icon: Icons.verified_outlined,
                    label: 'جودة البيانات',
                    onTap: () {
                      Navigator.pop(context);
                      widget.onViewDataQualityDetails?.call();
                    },
                  ),
                  _buildDrawerItem(
                    icon: Icons.receipt_long_outlined,
                    label: 'سجل التحليلات',
                    onTap: () => Navigator.pop(context),
                  ),
                  _buildDrawerItem(
                    icon: Icons.settings_outlined,
                    label: 'الإعدادات',
                    onTap: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),

            // Drawer Footer
            Container(
              padding: const EdgeInsets.all(12),
              decoration: const BoxDecoration(
                border: Border(
                  top: BorderSide(color: Color(0xFFE2E8F0)),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.attach_file_rounded,
                    size: 14,
                    color: Color(0xFF64748B),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      fileName,
                      style: const TextStyle(
                        fontSize: 10.5,
                        color: Color(0xFF64748B),
                        fontWeight: FontWeight.w600,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const Text(
                    'Quant v2.4',
                    style: TextStyle(
                      fontSize: 10,
                      fontFamily: 'monospace',
                      color: Color(0xFF94A3B8),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawerItem({
    required IconData icon,
    required String label,
    VoidCallback? onTap,
    bool isSelected = false,
    String? badgeText,
    Color? badgeBg,
    Color? badgeFg,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 2),
      decoration: BoxDecoration(
        color: isSelected
            ? const Color(0xFF005B41).withValues(alpha: 0.1)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
      ),
      child: ListTile(
        dense: true,
        leading: Icon(
          icon,
          size: 20,
          color:
              isSelected ? const Color(0xFF005B41) : const Color(0xFF64748B),
        ),
        title: Text(
          label,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            color:
                isSelected ? const Color(0xFF005B41) : const Color(0xFF334155),
          ),
        ),
        trailing: badgeText != null
            ? Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: badgeBg ?? const Color(0xFFE2E8F0),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  badgeText,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: badgeFg ?? const Color(0xFF475569),
                  ),
                ),
              )
            : null,
        onTap: onTap,
      ),
    );
  }


  Widget _buildEmptyMobileTab(String title, IconData icon, String subtitle) {
    return Expanded(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header card
            Container(
              padding: const EdgeInsets.all(16),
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
              child: Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: const Color(0xFFECFDF5),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFA7F3D0)),
                    ),
                    child: Icon(icon, color: const Color(0xFF005B41), size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          subtitle,
                          style: const TextStyle(
                            fontSize: 11,
                            color: Color(0xFF64748B),
                            height: 1.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Empty state placeholder
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 48),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 68,
                    height: 68,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      shape: BoxShape.circle,
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Icon(icon, size: 32, color: const Color(0xFF94A3B8)),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'قسم $title فارغ حالياً',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'هذا القسم فارغ حالياً، وسيتم تفعيله والعمل عليه لاحقاً.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      color: Color(0xFF64748B),
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: () {
                      setState(() => _navIndex = 0);
                      widget.onNavTabChanged?.call(0);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF005B41),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 11,
                      ),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    icon: const Icon(Icons.arrow_forward_rounded, size: 16),
                    label: const Text(
                      'العودة إلى لوحة التحليل',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // BOTTOM NAVIGATION BAR
  // ==========================================
  Widget _buildBottomNavigationBar() {
    final navItems = [
      {'title': 'التحليل', 'icon': Icons.insights_rounded},
      {'title': 'المبيعات', 'icon': Icons.point_of_sale_rounded},
      {'title': 'المخزون', 'icon': Icons.storefront_rounded},
      {'title': 'التنبيهات', 'icon': Icons.notifications_none_rounded},
      {'title': 'المزيد', 'icon': Icons.tune_rounded},
    ];

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(color: Color(0xFFE2E8F0), width: 1),
        ),
      ),
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          for (int i = 0; i < navItems.length; i++) ...[
            Expanded(
              child: GestureDetector(
                onTap: () {
                  setState(() => _navIndex = i);
                  widget.onNavTabChanged?.call(i);
                },
                behavior: HitTestBehavior.opaque,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      navItems[i]['icon'] as IconData,
                      size: 22,
                      color: _navIndex == i
                          ? const Color(0xFF005B41)
                          : const Color(0xFF94A3B8),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      navItems[i]['title'] as String,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight:
                            _navIndex == i ? FontWeight.bold : FontWeight.w500,
                        color: _navIndex == i
                            ? const Color(0xFF005B41)
                            : const Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _InteractiveMobileKpiCard extends StatefulWidget {
  final String title;
  final String value;
  final String unit;
  final String? subtitle;
  final String? badgeText;
  final Color? badgeBg;
  final Color? badgeColor;
  final IconData icon;
  final Color iconBg;
  final Color iconColor;

  const _InteractiveMobileKpiCard({
    required this.title,
    required this.value,
    required this.unit,
    this.subtitle,
    this.badgeText,
    this.badgeBg,
    this.badgeColor,
    required this.icon,
    required this.iconBg,
    required this.iconColor,
  });

  @override
  State<_InteractiveMobileKpiCard> createState() =>
      _InteractiveMobileKpiCardState();
}

class _InteractiveMobileKpiCardState extends State<_InteractiveMobileKpiCard> {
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
        transform: Matrix4.translationValues(0, _isHovered ? -4 : 0, 0),
        padding: const EdgeInsets.all(14),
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
              offset: _isHovered ? const Offset(0, 5) : const Offset(0, 2),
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
                  width: 32,
                  height: 32,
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
                  child: Icon(widget.icon, color: widget.iconColor, size: 18),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    widget.title,
                    textAlign: TextAlign.end,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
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
            const SizedBox(height: 12),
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
                      fontSize: 19,
                      fontWeight: FontWeight.w900,
                      color: _isHovered
                          ? const Color(0xFF005B41)
                          : const Color(0xFF0F172A),
                    ),
                    child: Text(widget.value),
                  ),
                  if (widget.unit.isNotEmpty) ...[
                    const SizedBox(width: 4),
                    Text(
                      widget.unit,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF64748B),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 8),
            if (widget.badgeText != null)
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerRight,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: widget.badgeBg ?? const Color(0xFFD1FAE5),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    widget.badgeText!,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: widget.badgeColor ?? const Color(0xFF065F46),
                    ),
                  ),
                ),
              )
            else if (widget.subtitle != null)
              Text(
                widget.subtitle!,
                style: const TextStyle(
                  fontSize: 10,
                  color: Color(0xFF94A3B8),
                  fontWeight: FontWeight.w500,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

